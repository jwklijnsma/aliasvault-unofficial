# Support and releases

## Getting help

Open an [issue in this repository](https://github.com/jwklijnsma/aliasvault-unofficial/issues) for anything about the Helm chart or the Proxmox LXC script. Please don't report these to the AliasVault team.

Does the problem also happen with an official installation? Then it belongs in the [AliasVault repository](https://github.com/aliasvault/aliasvault/issues).

Report security problems [privately](https://github.com/jwklijnsma/aliasvault-unofficial/security/advisories/new).

## New AliasVault versions

- **Helm chart:** Renovate checks for new AliasVault versions and opens a pull request, and a workflow opens an issue that tracks it. CI installs the chart with the new images, and fails if AliasVault has changed its settings or the nginx configuration that the chart is based on. A person merges the pull request, and the new chart is released right after that.
- **Proxmox LXC:** the script always installs the latest AliasVault release. CI runs it every week and for every new AliasVault version.

## Versions

This repository has its own version number, which is also the chart version. The [release notes](https://github.com/jwklijnsma/aliasvault-unofficial/releases) say which AliasVault version the chart installs.

## License

AGPL-3.0, the same as AliasVault.
