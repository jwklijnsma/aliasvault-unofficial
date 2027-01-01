# AliasVault Helm chart (unofficial)

Installs AliasVault on Kubernetes or OpenShift, using the official multi-container images. This is a community chart that the AliasVault team does not maintain or support.

```bash
helm install aliasvault oci://ghcr.io/jwklijnsma/charts/aliasvault \
  --namespace aliasvault --create-namespace \
  --set ingress.enabled=true \
  --set ingress.host=aliasvault.example.com
```

- Installation guide: https://jwklijnsma.github.io/aliasvault-unofficial/kubernetes/
- All settings: [values.yaml](https://github.com/jwklijnsma/aliasvault-unofficial/blob/main/charts/aliasvault/values.yaml)
- Problems and questions: https://github.com/jwklijnsma/aliasvault-unofficial/issues

## Design notes

- Nothing runs as root. The nginx configuration comes from a ConfigMap, because the image entrypoints rewrite files inside the image.
- The reverse proxy stays in front of the apps, because they trust the client IP headers it sets. The NetworkPolicy blocks other access.
- `templates/web-config.yaml` is based on `apps/server/nginx-80-443.conf` in the AliasVault repository. CI fails when that file changes upstream, see `ci/upstream-nginx.sha256`.
