## Home server configuration repository

This repository contains a personal homeserver setup composed of Docker Compose files, Dockerfiles, and configuration examples. It's intended for personal use and uses Traefik as the primary reverse proxy with Authelia for authentication and services such as Nextcloud, Vaultwarden, RustDesk, Glances, Redis, and a Gmail router.

## Quick summary
- Runtime: Docker Compose (v2+ / `docker compose`).
- Primary services: Traefik, Authelia, Nextcloud (and others defined in `homeserver`).
- Placeholder domain: `example.com` is used throughout example configs — replace with your real domain before use.

Installation (quick start)

1. Clone repository and replace placeholders in ".example" files to real data.


2. Start services with Docker Compose from the `homeserver` folder:

```bash
cd homeserver
docker compose up -d
```

Notes and configuration
- Replace `example.com` in all `.example` and sample config files with your real domain.
- Secrets and passwords are intentionally not committed. Look in `homeserver/storage.example` for example locations and keys; place real secrets under `homeserver/storage/` (or another secure path) and ensure they are excluded from git.

Detected compose files and helpers
- This repo contains multiple `docker-compose.*.yml` files and a main `docker-compose.yml` in the `homeserver` folder. There are also Dockerfiles under `homeserver/dockerfiles/` for custom builds (e.g., Nextcloud).

Services to highlight(you can find more detailed instructions on the services documentation)
- [Traefik](https://github.com/traefik/traefik)— reverse proxy and TLS.
- [Authelia](https://www.authelia.com/) — authentication/SSO gateway.
- [Nextcloud](https://nextcloud.com/) — file sync and collaboration.
- [Vaultwarden](https://github.com/dani-garcia/vaultwarden) — password manager backend.
- [RustDesk](https://rustdesk.com/) — remote desktop signaling.
- [Glances](https://github.com/nicolargo/glances) – dashboard to monitor your server.
- [Gmail router](https://github.com/ewoxej/gmail_router) – Home-made gmail router, that can delete unwanted emails.
- [Activepieces](https://github.com/activepieces/activepieces) — tool for automatization.

Security and backups
- Do NOT commit real secrets or passwords.
- Some backup scripts included, personally I store encrypted backups at free MEGA storage via megaCmd tool, and there are some scripts for performing that. To use these scripts: replace credentials in backup_config.sh.example to your own, add backup.sh execution to cron schedule. The scripts set including space management on cloud drive(i.e delete old backups). Script perform two type of backups - regular and compact, compact backup does not contain all the data, but as naming imply, more compact.

Updating
- To update containers, pull images and recreate services:

```bash
cd homeserver
docker compose pull
docker compose up -d
```

Troubleshooting
- If a service fails to start, inspect logs:

```bash
docker compose logs -f <service>
```