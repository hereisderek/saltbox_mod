# TubeHaus

Private YouTube client: a web UI plus a server that talks to YouTube for you. No Google account, no tracking.

- Upstream: https://github.com/biolend83/tubehaus (AGPL-3.0)
- Install: `sb install mod-tubehaus` (tag `tubehaus`; `tubehaus_server` is a companion role, tag `never`)
- URL: `https://tubehaus.<domain>`

## Containers

| Container | Role | Image | Port | Notes |
|---|---|---|---|---|
| `tubehaus` | `tubehaus` | `ghcr.io/biolend83/tubehaus-web` | 8080 | Caddy: web app + routing, behind Traefik. Asks the server who may come in. |
| `tubehaus-server` | `tubehaus_server` | `ghcr.io/biolend83/tubehaus` | 3010 (internal) | API, YouTube access, streams. WARP is off (`HT_WARP=0`), so no `NET_ADMIN` is needed. |

The server container is created before the web container (`tubehaus_role_depends_on`).

## Volumes

- `/opt/tubehaus/data` -> `/data` in `tubehaus-server` (library, accounts, settings, downloads).

## First start

A new server asks how it will be used. The setup code is in the server logs:

```
docker logs tubehaus-server
```

## Auth

Sign-in is handled by Traefik SSO (Authelia), the Saltbox default, and `tubehaus_role_auth` defaults to `none`, so TubeHaus
does not ask again and everyone who passes Authelia shares one library. The native apps cannot reach the server through Authelia.
For per-person libraries or app access, set `tubehaus_role_auth: "accounts"` (or `auto`, to choose on the settings page) and
`tubehaus_role_traefik_sso_middleware: ""`.

## Inventory overrides

```yaml
tubehaus_role_auth: "accounts"            # none (default, Authelia only), auto, basic, accounts
tubehaus_role_proxy: "host:port"            # send YouTube through your own proxy
tubehaus_role_docker_image_tag: "latest"
tubehaus_role_traefik_sso_middleware: ""
tubehaus_server_role_docker_envs_custom:
  HT_SUB_LANG: "en"
```

Accounts, guests, quality limits and single sign-on are set on the TubeHaus settings page.
