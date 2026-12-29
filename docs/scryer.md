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

## Library folders and permissions

The role creates `Media/{Movies,TV,Anime}` under `/mnt/unionfs` when they are missing
(add more with `scryer_role_library_paths_list_custom`). Scryer runs as `PUID:PGID`
with `UMASK=002`, so every folder in the library must be writable by that user or group.

The role cannot fix folders on the storage disks: they belong to the Proxmox host.
There, `tools/media-sync/media-perms.sh` (in `proxmox-services`) keeps every library
folder `group 1000`, setgid, with a default ACL, so folders created by the sync job
or by root stay writable.

## Settings to make after a clean install

These live in Scryer's database, not in this role:

- **Download client routing: turn off "remove completed"** for movies, series and anime.
  It is on by default, and Scryer then removes the download as soon as the seeding goal is
  met, before the host has verified the copy on bulk storage.
- Import mode `hardlink_or_copy` (the default). It copies silently when a hardlink is not
  possible, so check that an imported file has a link count of 2.
