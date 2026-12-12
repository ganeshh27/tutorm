#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

COMPOSE=(docker compose --parallel 1 --env-file .env.production -f compose.production.yaml)

if [[ ! -f .env.production ]]; then
  echo "Missing .env.production. Copy .env.production.example and fill in strong secrets first." >&2
  exit 1
fi

echo "Validating Docker Compose configuration..."
"${COMPOSE[@]}" config --quiet

echo "Building Tutorm images..."
"${COMPOSE[@]}" build api worker web

echo "Applying database migrations with the dedicated migration role..."
"${COMPOSE[@]}" --profile ops run --rm migrate

echo "Starting/updating Tutorm services..."
"${COMPOSE[@]}" up -d --remove-orphans

echo "Current service status:"
"${COMPOSE[@]}" ps
