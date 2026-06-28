#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$BASE_DIR"

if [ ! -f .env.production ]; then
  echo "Missing .env.production. Copy .env.production.example and fill secrets."
  exit 1
fi

set -a
source .env.production
set +a

TIMESTAMP="$(date +'%Y%m%d_%H%M%S')"
BACKUP_DIR="${BACKUP_DIR:-$BASE_DIR/backups}"
mkdir -p "$BACKUP_DIR"

DB_BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.dump"
REDIS_BACKUP_FILE="${BACKUP_DIR}/redis_${TIMESTAMP}.rdb"

echo "Creating PostgreSQL backup: $DB_BACKUP_FILE"
docker compose -f docker-compose.prod.yml exec -T postgres sh -c "export PGPASSWORD=\"$DB_PASSWORD\" && pg_dump -Fc -U \"$DB_USER\" \"$DB_NAME\"" > "$DB_BACKUP_FILE"

echo "Creating Redis backup: $REDIS_BACKUP_FILE"
docker compose -f docker-compose.prod.yml exec -T redis sh -c "redis-cli -a \"$REDIS_PASSWORD\" save"
REDIS_CONTAINER="$(docker compose -f docker-compose.prod.yml ps -q redis)"
docker cp "$REDIS_CONTAINER":/data/dump.rdb "$REDIS_BACKUP_FILE"

echo "Backup complete."
echo "PostgreSQL: $DB_BACKUP_FILE"
echo "Redis: $REDIS_BACKUP_FILE"
