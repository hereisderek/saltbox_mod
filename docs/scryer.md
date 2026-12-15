# Scryer - Technical Service Documentation

**App Name**: `scryer`
**Upstream**: https://github.com/scryer-media/scryer (docs: https://www.scryer.media/scryer/docs/)
**Role Path**: `roles/scryer`
**Install tag**: `scryer` (`sb install mod-scryer` / `sb install sandbox-scryer`)

Scryer is a single-binary media manager for movies, TV and anime (Sonarr + Radarr + Seerr + Bazarr in one).

| Parameter | Default | Notes |
|---|---|---|
| Subdomain | `scryer` | `https://scryer.<domain>` |
| Internal port | `8080` | `SCRYER_BIND=0.0.0.0:8080` in the image |
| AppData | `/opt/scryer` -> `/config` | SQLite DB at `/config/scryer.db` |
| Media | `/mnt` (added by Saltbox) | Shared with download clients so hardlinks work |
| Image | `ghcr.io/scryer-media/scryer:latest` | |
| SSO | Authelia via `traefik_default_sso_middleware` | Scryer itself ships authless on first boot |

## Overrides (`inventories/host_vars/localhost.yml`)

```yaml
scryer_role_docker_envs_custom:
  SCRYER_AUTH_ENABLED: "true"
  SCRYER_ADMIN_PASSWORD: "change-me"   # only seeds a fresh DB
scryer_role_docker_volumes_custom: []
scryer_role_traefik_sso_middleware: ""  # disable Authelia in front
```

Then configure libraries, indexers and download clients in the Scryer UI.
