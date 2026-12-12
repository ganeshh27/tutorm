# Tutorm

Multi-tenant coaching institute operating system.

## Technology baseline
- Runtime: Node.js 26 LTS
- Web: Vue 3, TypeScript, Vite, Tailwind CSS 4, PrimeVue 4
- API: NestJS 12 with Fastify 5
- Data: PostgreSQL 18, Prisma ORM 7
- Background jobs/cache: Redis 8, BullMQ

## Repository layout
- `apps/api`: NestJS API and Prisma schema/migrations
- `apps/web`: Vue application
- `apps/worker`: BullMQ worker process
- `infra/docker`: Dockerfiles, reverse proxy and database bootstrap
- `docs`: architecture and operations documentation

## Local setup
1. `cp .env.example .env`
2. `docker compose up -d postgres redis`
3. `npm install`
4. `npm run prisma:generate`
5. `npm run dev`

API: `http://localhost:3000`; Web: `http://localhost:5173`.
Health endpoints: `/api/v1/health/live` and `/api/v1/health/ready`.

## Initial FasterHost staging deployment
The repository includes a single-VPS Docker Compose deployment intended for a monthly FasterHost Ubuntu 24.04 VPS:
- `compose.production.yaml`
- `infra/docker/`
- `.env.production.example`
- `scripts/deploy-vps.sh`
- `docs/operations/fasterhost-vps.md`

Follow the deployment guide. Never commit a populated `.env.production` file.

## Database security
The initial schema establishes tenants, global user identities, tenant memberships and branches. PostgreSQL RLS is enabled and forced on tenant-owned membership and branch records. Tenant queries must run in a transaction that sets transaction-local `app.tenant_id` only after resolving a verified hostname and authenticated membership. The production DB role must not own tables or have `BYPASSRLS`.

RLS is defence in depth, not a replacement for RBAC or service-level authorization.

## Development status
This first increment provides workspace/app shells, local PostgreSQL and Redis, an initial data model, and RLS migration. Login/session flows, tenant resolution, permission enforcement and institute modules are not complete. Do not use with production customer data yet.

The FasterHost deployment is a staging environment on one server, not an HA deployment. No cloud resources or production deployment are provisioned by this repository.
