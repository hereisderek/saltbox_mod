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

Before the container is created, the role checks `Media/{Movies,TV,Anime}` under `/mnt/unionfs`,
as the Saltbox user:

- a missing folder is created with mode `2775` (group-writable, setgid);
- a folder that user owns but that lacks group write or setgid is corrected;
- anything else it cannot write to (another owner, not a directory, a parent that does not allow
  creating it) stops the role with the folder's name and what to fix.

Folders deeper in the library are not checked. Scryer runs as `PUID:PGID` with `UMASK=002`, so
every folder it imports into must be writable by that user or group, including folders created by
other users or jobs; a setgid bit and a default ACL on the library folders keep new ones that way.

Add paths with `scryer_role_library_paths_list_custom`. For a different layout, replace the list with
`scryer_role_library_paths_list` (an empty list disables the check).

## Settings to make after a clean install

These live in Scryer's database, not in this role:

- **Download client routing: turn off "remove completed"** for movies, series and anime.
  It is on by default, and Scryer then removes the download as soon as the seeding goal is
  met, which may be before anything else you run has copied or checked the file.
- Import mode `hardlink_or_copy` (the default). It copies silently when a hardlink is not
  possible, so check that an imported file has a link count of 2.
- **Codec order (AV1, then x265, then x264), leaning to smaller files.** This takes two settings.
  1. Per profile: under **Settings → Quality Profiles**, in each profile in use (movies, series,
     anime), open **Scoring overrides** and set **Allow x265 at non-4K** and
     **Prefer compact encodes** to **Yes**.
  2. Once, for everything: under **Automation → Rules → Scoring Rules**, choose **Create new rule**,
     name it `Codec order: AV1 first`, paste the text below into **Rego Source**, leave
     **Applied Facets** empty, keep it **Enabled** and choose **Create rule**.

  ```rego
  # Order of codecs below 4K: AV1, then x265, then x264.
  score_entry["video_codec_av1_first"] := 20 if {
    input.release.video_codec == "AV1"
    lower(object.get(input.release, "quality", "")) != "2160p"
  }
  ```

  2160p is left out so the rule does not change 4K scoring. The 20 points were chosen against the
  default **Scoring persona**, **Balanced**.

  Do not use the video codec allowlist for this: Scryer stores it as an unordered set and reads it
  back alphabetically, which scores x264 above x265. Release group reputation scores can still
  outweigh the codec difference.
