# Tutorm

Multi-tenant coaching institute operating system.

## Technology

- Web: Vue 3, TypeScript, Vite, Tailwind CSS, PrimeVue
- API: Node.js, NestJS, Fastify, TypeScript
- Data: PostgreSQL, Prisma
- Jobs/cache: Redis, BullMQ
- Local infrastructure: Docker Compose
- API contract: REST + OpenAPI

## Repository layout

```
apps/
  api/          NestJS API
  web/          Vue application
  worker/       BullMQ worker process
packages/
  config/       Shared TypeScript and lint configuration
  contracts/    Shared API contracts and DTOs
infra/
  docker/       Local and deployment container assets
docs/
  architecture/ Architecture decisions and security model
```

## Development status

This repository is being initialized in increments. The first milestone establishes the workspace, local infrastructure, API bootstrap and database foundation. Authentication, tenant membership and tenant-scoped data access will be implemented before institute-facing business modules.

## Local prerequisites

- Node.js 22 LTS
- npm 10+
- Docker Desktop / Docker Engine with Compose

## Local setup

```bash
cp .env.example .env
docker compose up -d postgres redis
npm install
npm run dev
```

See the workspace package scripts as each application is added.

## Security principles

- Never trust a tenant identifier supplied by an untrusted client.
- Resolve active tenant context from authenticated membership and verified host/domain.
- Apply tenant scoping in application services and PostgreSQL Row Level Security (RLS).
- Use a non-owner application database role without BYPASSRLS.
- Keep secrets out of source control.
- Treat file access, queues, caches, reporting and exports as tenant-isolated surfaces.
- Use auditable, idempotent operations for financial and examination workflows.

## Deployment

Production infrastructure will be provisioned separately from this source repository. No cloud credentials or production secrets belong in Git.
