# AliasVault Unofficial

**Community installation methods for [AliasVault](https://github.com/aliasvault/aliasvault)**, the self-hosted password and email alias manager.

!!! warning "Not an official AliasVault project"
    The AliasVault team does not maintain or support this project. The official ways to self-host are `install.sh` and the all-in-one Docker image, see the [AliasVault documentation](https://docs.aliasvault.com/).

<div class="grid cards" markdown>

-   :material-kubernetes: **[Kubernetes and OpenShift](kubernetes.md)**

    A Helm chart that runs the official images without root.

-   :material-server: **[Proxmox LXC](proxmox-lxc.md)**

    A script that creates a container and runs the official `install.sh` in it.

-   :material-cog: **[Settings](settings.md)**

    Every AliasVault setting, for both methods.

-   :material-package-variant-closed: **[OCI repository](oci-repository.md)**

    Where the chart is published, with Argo CD and Flux.

-   :material-lifebuoy: **[Support and releases](support.md)**

    Where to ask for help, and how new AliasVault versions are followed.

</div>

Both methods use the unmodified AliasVault images. Nothing in AliasVault itself is changed or rebuilt.
