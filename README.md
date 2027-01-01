# AliasVault Unofficial

[![Helm chart](https://github.com/jwklijnsma/aliasvault-unofficial/actions/workflows/helm-chart.yml/badge.svg)](https://github.com/jwklijnsma/aliasvault-unofficial/actions/workflows/helm-chart.yml)
[![Proxmox LXC](https://github.com/jwklijnsma/aliasvault-unofficial/actions/workflows/proxmox-lxc.yml/badge.svg)](https://github.com/jwklijnsma/aliasvault-unofficial/actions/workflows/proxmox-lxc.yml)
[![Docs](https://github.com/jwklijnsma/aliasvault-unofficial/actions/workflows/docs.yml/badge.svg)](https://jwklijnsma.github.io/aliasvault-unofficial/)
[![Release](https://img.shields.io/github/v/release/jwklijnsma/aliasvault-unofficial?sort=semver)](https://github.com/jwklijnsma/aliasvault-unofficial/releases)

Community installation methods for [AliasVault](https://github.com/aliasvault/aliasvault), the self-hosted password and email alias manager.

> [!IMPORTANT]
> This is **not** an official AliasVault project, and the AliasVault team does not support it. The official ways to self-host are `install.sh` and the all-in-one Docker image, see [docs.aliasvault.com](https://docs.aliasvault.com/). Report problems with this project [here](https://github.com/jwklijnsma/aliasvault-unofficial/issues).

📖 **Documentation: <https://jwklijnsma.github.io/aliasvault-unofficial/>**

## Kubernetes and OpenShift

A Helm chart that runs the official images without root, with Ingress, OpenShift Route, external PostgreSQL and optional SMTP.

```bash
helm install aliasvault oci://ghcr.io/jwklijnsma/charts/aliasvault \
  --namespace aliasvault --create-namespace \
  --set ingress.enabled=true \
  --set ingress.host=aliasvault.example.com
```

[Installation guide](https://jwklijnsma.github.io/aliasvault-unofficial/kubernetes/) · [OCI repository](https://jwklijnsma.github.io/aliasvault-unofficial/oci-repository/) · [Settings](https://jwklijnsma.github.io/aliasvault-unofficial/settings/)

## Proxmox LXC

A script that creates an unprivileged Ubuntu 26.04 LTS container on your Proxmox VE host and runs the official `install.sh` in it.

```bash
curl -fsSL https://raw.githubusercontent.com/jwklijnsma/aliasvault-unofficial/main/proxmox/create-lxc.sh -o create-lxc.sh
bash create-lxc.sh
```

To update AliasVault later, with a snapshot or backup first:

```bash
curl -fsSL https://raw.githubusercontent.com/jwklijnsma/aliasvault-unofficial/main/proxmox/update-lxc.sh -o update-lxc.sh
bash update-lxc.sh
```

[Installation guide](https://jwklijnsma.github.io/aliasvault-unofficial/proxmox-lxc/) · [Settings](https://jwklijnsma.github.io/aliasvault-unofficial/settings/)

## Test status

| | Tested in CI | Tested on real hardware |
|---|---|---|
| Helm chart | Install, and upgrade from the last release, on kind, with the restricted Pod Security Standard and a random user ID | Not yet on OpenShift |
| Proxmox LXC | Install, restart, update from an old version and rollback in an unprivileged container, with stand-ins for the Proxmox commands | Not yet on Proxmox VE |

Did you try one of these? Please [share the result](https://github.com/jwklijnsma/aliasvault-unofficial/issues).

## License

[AGPL-3.0](LICENSE.md), the same as AliasVault.
