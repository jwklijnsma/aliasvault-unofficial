# Settings

Every setting in AliasVault's [`.env.example`](https://github.com/aliasvault/aliasvault/blob/main/.env.example) and where to set it. CI fails when a new AliasVault version adds or removes a setting, so this list stays complete.

For the Proxmox LXC script, put `AV_` in front of the name. For example, `PUBLIC_REGISTRATION_ENABLED` becomes `AV_PUBLIC_REGISTRATION_ENABLED`.

| AliasVault setting | Helm value | Proxmox LXC script |
|---|---|---|
| `PUBLIC_REGISTRATION_ENABLED` | `config.publicRegistrationEnabled` | yes |
| `IP_LOGGING_ENABLED` | `config.ipLoggingEnabled` | yes |
| `MAX_UPLOAD_SIZE_MB` | `config.maxUploadSizeMb` | yes |
| `ADMIN_IP_ALLOWLIST` | `config.adminIpAllowlist` | yes |
| `TRUSTED_PROXIES` | `config.trustedProxies` | yes |
| `PRIVATE_EMAIL_DOMAINS` | `config.privateEmailDomains` | yes |
| `HIDDEN_PRIVATE_EMAIL_DOMAINS` | `config.hiddenPrivateEmailDomains` | yes |
| `SMTP_ADVERTISED_HOSTNAME` | `smtp.advertisedHostname` | yes |
| `SMTP_TLS_ENABLED` | on when `smtp.tls.existingSecret` is set | yes, add the certificate after the installation |
| `SMTP_PORT` | `smtp.service.port` | yes |
| `SMTP_TLS_PORT` | `smtp.service.submissionPort` | yes |
| `POSTGRES_HOST` | `externalDatabase.host` | after the installation |
| `POSTGRES_PORT` | `externalDatabase.port` | after the installation |
| `POSTGRES_DATABASE` | `externalDatabase.database` | after the installation |
| `POSTGRES_USER` | `externalDatabase.user` | after the installation |
| `HOSTNAME` | `ingress.host` or `route.host` | yes |
| `HTTP_PORT`, `HTTPS_PORT` | not needed, the Ingress or Route decides | yes |
| `FORCE_HTTPS_REDIRECT` | not needed, set it on the Ingress. The Route always redirects | yes |
| `LETSENCRYPT_ENABLED` | not needed, use cert-manager | with `./install.sh configure-ssl` |
| `SECRETS_PATH` | not needed, the chart mounts the secrets | yes |

The chart also sets the support email address of the web app with `config.supportEmail`.

## Lists

In the Helm chart, settings with several values are YAML lists. In the LXC script they are separated by commas, like in `.env`.

=== "Helm"

    ```yaml
    config:
      privateEmailDomains: [example.com, example.org]
      adminIpAllowlist: [private, 203.0.113.0/24]
      trustedProxies: [192.168.1.10]
    ```

=== "Proxmox LXC"

    ```bash
    AV_PRIVATE_EMAIL_DOMAINS=example.com,example.org \
    AV_ADMIN_IP_ALLOWLIST=192.168.0.0/16,203.0.113.0/24 \
    AV_TRUSTED_PROXIES=192.168.1.10 \
    bash create-lxc.sh
    ```

`private` stands for all private IPv4 ranges. In `.env` it only works on its own, not in a list.

## Other environment variables (Helm)

Use `extraEnv` for anything that is not in the table, such as the log level of the .NET apps. It applies to the API, admin, task runner and SMTP service:

```yaml
extraEnv:
  - name: Logging__LogLevel__Default
    value: Information
```

`api.extraEnv`, `admin.extraEnv`, `taskRunner.extraEnv` and `smtp.extraEnv` do the same for one service.

All other chart options, such as resources, storage and node selection, are in [values.yaml](https://github.com/jwklijnsma/aliasvault-unofficial/blob/main/charts/aliasvault/values.yaml).
