#!/usr/bin/env bash
# Nightly Postgres backup for the CourierDesk stack.
# Run inside the box next to docker-compose.yml (cron: 02:15 daily).
# Dumps land in ./backups with 14 days of local retention; copy them to
# the owner PC regularly with: instabox pull <box> /data/home/courierdesk/infra/backups
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p backups
stamp="$(date +%Y%m%d_%H%M%S)"
file="backups/courierdesk_$stamp.dump"

docker compose exec -T postgres pg_dump -U "${POSTGRES_USER:-courierdesk}" \
  -Fc -d "${POSTGRES_DB:-courierdesk}" > "$file"

echo "backup written: $file ($(stat -c%s "$file") bytes)"

# Retention: keep the newest 14 dumps.
ls -t backups/courierdesk_*.dump 2>/dev/null | tail -n +15 | xargs -r rm -f
