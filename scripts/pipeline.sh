#!/usr/bin/env bash
# Run from infra with Bash. KEEP_UP=1 preserves containers and volumes.
set -euo pipefail
cd "$(dirname "$0")/.."

stage() { printf '\n========== %s ==========\n' "$*"; }

check_service() (
  stage "unit: $1"
  cd "../$1"
  npm ci --legacy-peer-deps --no-audit --no-fund
  npm run lint
  npm test
  npm run build
)

for service in account auth transaction; do
  check_service "$service"
done

cleanup() {
  if [ "${KEEP_UP:-0}" != "1" ]; then
    stage "down"
    docker compose down -v --remove-orphans
  fi
}
trap cleanup EXIT

stage "integration: docker compose up"
if ! docker compose up -d --build --wait --wait-timeout 300; then
  docker compose ps -a
  docker compose logs --tail=80 account auth transaction account_migration transaction_migration
  exit 1
fi
docker compose ps

stage "integration: tests"
if ! node --test "tests/*.test.mjs"; then
  docker compose logs --tail=80 account auth transaction
  exit 1
fi

stage "PIPELINE PASSED"
