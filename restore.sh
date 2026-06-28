#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
  cat <<EOF
Usage: $0 <postgres-backup.dump> [redis-backup.rdb]
EOF
  exit 1
fi

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$BASE_DIR"

if [ ! -f .env.production ]; then
  echo "Missing .env.production. Copy .env.production.example and fill secrets."
  exit 1
fi

set -a
source .env.production
set +a

POSTGRES_BACKUP="$1"
REDIS_BACKUP="${2:-}"

if [ ! -f "$POSTGRES_BACKUP" ]; then
  echo "PostgreSQL backup file not found: $POSTGRES_BACKUP"
  exit 1
fi

echo "Restoring PostgreSQL from $POSTGRES_BACKUP"
docker compose -f docker-compose.prod.yml exec -T postgres sh -c "export PGPASSWORD=\"$DB_PASSWORD\" && pg_restore --clean --no-owner -d \"$DB_NAME\"" < "$POSTGRES_BACKUP"

if [ -n "$REDIS_BACKUP" ]; then
  if [ ! -f "$REDIS_BACKUP" ]; then
    echo "Redis backup file not found: $REDIS_BACKUP"
    exit 1
  fi

  echo "Restoring Redis from $REDIS_BACKUP"
  docker compose -f docker-compose.prod.yml stop redis
  REDIS_CONTAINER="$(docker compose -f docker-compose.prod.yml ps -q redis)"
  docker cp "$REDIS_BACKUP" "${REDIS_CONTAINER}:/data/dump.rdb"
  docker compose -f docker-compose.prod.yml start redis
fi

echo "Restore complete."
