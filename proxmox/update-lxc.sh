#!/usr/bin/env bash
# Updates AliasVault in a container made by create-lxc.sh. Makes a snapshot or backup first, and
# checks that the new version works. Run this as root on the Proxmox VE host:
#   ./update-lxc.sh              finds the AliasVault container
#   ./update-lxc.sh 105          updates container 105
#   CT_YES=true ./update-lxc.sh  asks no questions
#
# Unofficial community script, not maintained by the AliasVault team:
# https://github.com/jwklijnsma/aliasvault-unofficial

set -euo pipefail

CT_ID="${1:-${CT_ID:-}}"              # Default: the only running container with AliasVault
CT_BACKUP="${CT_BACKUP:-auto}"        # auto = snapshot, or a backup if that isn't possible. Or: snapshot, backup, none
CT_BACKUP_STORAGE="${CT_BACKUP_STORAGE:-}" # Default: the first storage that accepts backups
CT_YES="${CT_YES:-false}"             # true = don't ask questions

INSTALL_DIR="/opt/aliasvault"
RELEASES_URL="https://github.com/aliasvault/aliasvault/releases/latest"
UPDATING=false
RESTORE_HELP=""

info() { printf '\033[0;36m> %s\033[0m\n' "$1"; }
fail() { printf '\033[0;31mError: %s\033[0m\n' "$1" >&2; exit 1; }

on_exit() {
    local exit_code=$?
    if [ "$exit_code" -ne 0 ] && [ "$UPDATING" = true ]; then
        printf '\nThe update did not finish. To see what is wrong:\n' >&2
        printf '  pct enter %s\n  cd %s && docker compose ps && docker compose logs --tail 50\n' "$CT_ID" "$INSTALL_DIR" >&2
        printf '%s\n' "$RESTORE_HELP" >&2
    fi
}
trap on_exit EXIT

in_container() { pct exec "$CT_ID" -- "$@" </dev/null; }

# Prints a value from AliasVault's .env file.
setting() {
    in_container cat "$INSTALL_DIR/.env" | tr -d '\r' | awk -v key="$1=" '!found && index($0, key) == 1 { print substr($0, length(key) + 1); found = 1 }'
}

find_container() {
    local id
    local -a found=()
    while read -r id; do
        if pct exec "$id" -- test -f "$INSTALL_DIR/install.sh" </dev/null 2>/dev/null; then
            found+=("$id")
        fi
    done < <(pct list | awk 'NR > 1 && $2 == "running" { print $1 }')

    case "${#found[@]}" in
        0) fail "No running container with AliasVault in $INSTALL_DIR was found. Start it, or give its ID: update-lxc.sh <ID>" ;;
        1) CT_ID="${found[0]}" ;;
        *) fail "Several containers run AliasVault (${found[*]}). Give the ID: update-lxc.sh <ID>" ;;
    esac
}

check_host() {
    [ "$(id -u)" -eq 0 ] || fail "Run this script as root."
    command -v pct >/dev/null || fail "Run this script on a Proxmox VE host."
    [[ "$CT_BACKUP" =~ ^(auto|snapshot|backup|none)$ ]] || fail "CT_BACKUP must be auto, snapshot, backup or none."
    [ -n "$CT_ID" ] || find_container
    [ "$(pct status "$CT_ID")" = "status: running" ] || fail "Container $CT_ID is not running."
    in_container test -f "$INSTALL_DIR/install.sh" || fail "Container $CT_ID has no AliasVault in $INSTALL_DIR."
}

confirm_update() {
    cat <<EOF

AliasVault in container $CT_ID will be updated:

  From:   ${CURRENT:-unknown}
  To:     $LATEST
  Backup: $CT_BACKUP

AliasVault is not available during the update. Read the release notes first:
  https://github.com/aliasvault/aliasvault/releases

EOF
    [ "$CT_YES" = true ] && return
    local reply
    read -r -p "Continue? [y/N]: " reply
    [[ "$reply" =~ ^[Yy]$ ]] || { echo "Cancelled, nothing was changed."; exit 0; }
}

make_snapshot() {
    # Snapshot names can't contain dots.
    local name
    name="before-${LATEST//./-}-$(date +%Y%m%d%H%M%S)"
    info "Making snapshot $name"
    pct snapshot "$CT_ID" "$name" --description "Before the update to AliasVault $LATEST" || return 1
    RESTORE_HELP=$(printf '\nTo go back to the old version (changes since the snapshot are lost):\n  pct rollback %s %s --start' "$CT_ID" "$name")
    CLEANUP_HELP=$(printf '\nRemove the snapshot when everything works:\n  pct delsnapshot %s %s' "$CT_ID" "$name")
}

make_backup() {
    if [ -z "$CT_BACKUP_STORAGE" ]; then
        CT_BACKUP_STORAGE=$(pvesm status --content backup | awk 'NR > 1 && $3 == "active" && !found { found = $1 } END { print found }')
    fi
    [ -n "$CT_BACKUP_STORAGE" ] || fail "No storage accepts backups. Make a backup yourself, then run this again with CT_BACKUP=none."
    info "Making a backup on storage $CT_BACKUP_STORAGE"
    # --remove 0: never delete older backups.
    vzdump "$CT_ID" --storage "$CT_BACKUP_STORAGE" --mode snapshot --compress zstd --remove 0 || fail "The backup failed, nothing was updated."
    RESTORE_HELP=$(printf '\nTo go back to the old version, restore the backup on storage %s in the Proxmox web interface.' "$CT_BACKUP_STORAGE")
}

save_container() {
    case "$CT_BACKUP" in
        none) ;;
        snapshot) make_snapshot || fail "The snapshot failed, nothing was updated. The storage may not support it: try CT_BACKUP=backup." ;;
        backup) make_backup ;;
        auto) make_snapshot || { info "A snapshot is not possible, making a backup instead"; make_backup; } ;;
    esac
}

# shellcheck disable=SC2016 # The quoted code runs, and expands its variables, inside the container.
update_aliasvault() {
    UPDATING=true
    info "Updating AliasVault"
    # install.sh update -y stops after it has updated itself, without updating AliasVault.
    # So update install.sh first.
    in_container bash -euo pipefail -c '
        export LC_ALL=C.UTF-8
        cd "$1"
        ./install.sh update-installer -y
        ./install.sh update -y
    ' _ "$INSTALL_DIR"
}

check_update() {
    local version port
    version=$(setting ALIASVAULT_VERSION)
    [ "$version" = "$LATEST" ] || fail "AliasVault is still on version ${version:-unknown}."

    info "Waiting for AliasVault"
    port=$(setting HTTPS_PORT)
    # The first start can take long, because it migrates the database.
    for _ in $(seq 120); do
        if [ "$(in_container curl -fsSk --max-time 10 "https://localhost:${port:-443}/api" 2>/dev/null)" = OK ]; then
            return
        fi
        sleep 5
    done
    fail "AliasVault $LATEST does not respond."
}

main() {
    local url
    CLEANUP_HELP=""
    check_host
    CURRENT=$(setting ALIASVAULT_VERSION)
    url=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "$RELEASES_URL") || fail "Cannot reach GitHub."
    LATEST="${url##*/}"
    [[ "$LATEST" =~ ^[0-9]+\.[0-9]+\.[0-9]+ ]] || fail "Cannot find the latest AliasVault version."

    if [ "$CURRENT" = "$LATEST" ]; then
        echo "AliasVault in container $CT_ID is already on the latest version ($LATEST)."
        return
    fi

    confirm_update
    save_container
    update_aliasvault
    check_update
    UPDATING=false

    printf '\nAliasVault in container %s now runs version %s.\n%s\n' "$CT_ID" "$LATEST" "$CLEANUP_HELP"
}

main "$@"
