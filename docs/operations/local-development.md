# Local development

## Prerequisites

- Node.js 26 LTS
- npm 11+
- Docker Desktop or Docker Engine with Docker Compose

## Start

```bash
cp .env.example .env
docker compose up -d postgres redis
npm install
npm run prisma:generate
npm run dev
```

## Useful commands

```bash
npm run dev                 # API, web and worker
npm run build               # Build all workspaces
npm run typecheck           # Type-check all workspaces
npm run db:migrate          # Create/apply a local Prisma migration
npm run db:deploy           # Apply committed migrations (deployment)
docker compose logs -f      # Follow local service logs
docker compose down         # Stop services; named volumes are retained
```

The first migration is checked in. On a fresh local database, use `npm run db:migrate` after installing dependencies and generating the Prisma client.

Local credentials are for development only. Do not reuse them in staging or production.
