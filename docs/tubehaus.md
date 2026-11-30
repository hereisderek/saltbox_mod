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

`tubehaus_role_auth` (default `auto`): `auto` lets the server decide from its settings page; `none`, `basic`, `accounts` fix it
(see upstream `deploy/Caddyfile.docker`). The Traefik SSO middleware (Authelia) stays on by default, so you sign in twice and the
native apps cannot reach the server. To use the apps, set `tubehaus_role_traefik_sso_middleware: ""` and let TubeHaus handle sign-in.

## Inventory overrides

```yaml
tubehaus_role_auth: "accounts"
tubehaus_role_proxy: "host:port"            # send YouTube through your own proxy
tubehaus_role_docker_image_tag: "latest"
tubehaus_role_traefik_sso_middleware: ""
tubehaus_server_role_docker_envs_custom:
  HT_SUB_LANG: "en"
```

Accounts, guests, quality limits and single sign-on are set on the TubeHaus settings page.
