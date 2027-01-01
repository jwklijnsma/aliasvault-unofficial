# Support and releases

## Getting help

Open an [issue in this repository](https://github.com/jwklijnsma/aliasvault-unofficial/issues) for anything about the Helm chart or the Proxmox LXC script. Please don't report these to the AliasVault team.

Does the problem also happen with an official installation? Then it belongs in the [AliasVault repository](https://github.com/aliasvault/aliasvault/issues).

Report security problems [privately](https://github.com/jwklijnsma/aliasvault-unofficial/security/advisories/new).

## New AliasVault versions

- **Helm chart:** Renovate opens a pull request when a new AliasVault version is out. CI installs the chart with the new images, and checks if the upstream nginx configuration that the chart is based on has changed.
- **Proxmox LXC:** the script always installs the latest AliasVault release. CI runs it every week.

## Versions

This repository has its own version number, which is also the chart version. The [release notes](https://github.com/jwklijnsma/aliasvault-unofficial/releases) say which AliasVault version the chart installs.

## License

AGPL-3.0, the same as AliasVault.
