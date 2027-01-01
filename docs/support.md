# Support and releases

## Getting help

Open an [issue in this repository](https://github.com/jwklijnsma/aliasvault-unofficial/issues) for anything about the Helm chart or the Proxmox LXC script. Please don't report these to the AliasVault team.

Does the problem also happen with an official installation? Then it belongs in the [AliasVault repository](https://github.com/aliasvault/aliasvault/issues).

Report security problems [privately](https://github.com/jwklijnsma/aliasvault-unofficial/security/advisories/new).

## New AliasVault versions

- **Helm chart:** Renovate checks for new AliasVault versions and opens a pull request, and a workflow opens an issue that tracks it. CI installs the chart with the new images, and fails if AliasVault has changed its settings or the nginx configuration that the chart is based on. A person merges the pull request, and the new chart is released right after that.
- **Proxmox LXC:** the script always installs the latest AliasVault release, and [the update script](proxmox-lxc.md#update) updates an existing container. CI runs it every week and for every new AliasVault version.

## Tests for every release

Each release of the Helm chart goes through these steps on a [kind](https://kind.sigs.k8s.io/) cluster with the restricted Pod Security Standard:

1. A new installation, then a change to a random user ID like OpenShift assigns.
2. An upgrade from the last release, which must keep the secrets and the database volume.
3. After publishing: an installation of the published chart from the [OCI repository](oci-repository.md).

The chart is only published when the first two pass. They also run on every pull request that changes the chart.

## Versions

This repository has its own version number, which is also the chart version. The [release notes](https://github.com/jwklijnsma/aliasvault-unofficial/releases) say which AliasVault version the chart installs.

## License

AGPL-3.0, the same as AliasVault.
