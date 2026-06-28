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

if [ -z "${API_HOST:-}" ] || [ -z "${ADMIN_HOST:-}" ] || [ -z "${AGENT_HOST:-}" ]; then
  echo "Missing API_HOST, ADMIN_HOST, or AGENT_HOST in .env.production."
  exit 1
fi

check_url() {
  local url="$1"
  echo "Checking $url"
  curl -fsSL --retry 3 --retry-delay 2 "$url" > /dev/null
  echo "OK: $url"
}

check_url "https://${API_HOST}/health"
check_url "https://${ADMIN_HOST}/"
check_url "https://${AGENT_HOST}/"

echo "All health checks passed."
