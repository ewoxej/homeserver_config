#!/usr/bin/env bash

set -euo pipefail

COMPOSE_DIR="/home/server_admin/homeserver"
URL="https://idm.ewoxej.site/api/health"

if /usr/bin/curl \
    --silent \
    --show-error \
    --fail \
    --max-time 15 \
    "$URL" >/dev/null; then
    exit 0
fi

echo "$(date): Authelia health check failed, restarting..."

cd "$COMPOSE_DIR"

/usr/bin/docker compose down authelia
sleep 5
/usr/bin/docker compose up -d