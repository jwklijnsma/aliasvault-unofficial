# OCI repository

Every release publishes the Helm chart as an OCI artifact in the GitHub Container Registry. It is public, so you don't need to log in or run `helm repo add`.

```
oci://ghcr.io/jwklijnsma/charts/aliasvault
```

All versions are on the [package page](https://github.com/jwklijnsma/aliasvault-unofficial/pkgs/container/charts%2Faliasvault). You need Helm 3.8 or newer.

## Look at the chart

```bash
helm show chart oci://ghcr.io/jwklijnsma/charts/aliasvault
helm show values oci://ghcr.io/jwklijnsma/charts/aliasvault > values.yaml
```

`appVersion` in the first command is the AliasVault version. Without `--version`, Helm uses the newest chart.

## Install a fixed version

```bash
helm upgrade --install aliasvault oci://ghcr.io/jwklijnsma/charts/aliasvault \
  --version <chart version> \
  --namespace aliasvault --create-namespace -f values.yaml
```

See [Kubernetes and OpenShift](kubernetes.md) for the values you need.

## Argo CD

Leave out `oci://` in `repoURL`. Set `secrets.existingSecret` too, see [Argo CD](kubernetes.md#argo-cd) for a full example.

```yaml
source:
  repoURL: ghcr.io/jwklijnsma/charts
  chart: aliasvault
  targetRevision: <chart version>
```

## Flux

```yaml
apiVersion: source.toolkit.fluxcd.io/v1
kind: OCIRepository
metadata:
  name: aliasvault
  namespace: aliasvault
spec:
  interval: 12h
  url: oci://ghcr.io/jwklijnsma/charts/aliasvault
  ref:
    tag: <chart version>
---
apiVersion: helm.toolkit.fluxcd.io/v2
kind: HelmRelease
metadata:
  name: aliasvault
  namespace: aliasvault
spec:
  interval: 1h
  chartRef:
    kind: OCIRepository
    name: aliasvault
  valuesFrom:
    - kind: ConfigMap
      name: aliasvault-values
```

## Use your own registry

To install without access to `ghcr.io`, copy the chart to your own registry:

```bash
helm pull oci://ghcr.io/jwklijnsma/charts/aliasvault --version <chart version>
helm push aliasvault-<chart version>.tgz oci://registry.example.com/charts
```

Copy the AliasVault images as well, and point the chart to them:

```yaml
image:
  registry: registry.example.com/aliasvault
```

The images are `postgres`, `api`, `admin`, `client`, `reverse-proxy`, `task-runner` and, for email, `smtp`, with the AliasVault version as tag.
