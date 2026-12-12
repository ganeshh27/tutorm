# ADR-001: Platform foundation and tenant isolation

- Status: Accepted
- Date: 2026-12-12

## Context

Tutorm is a multi-tenant SaaS operating system for coaching and training institutes. Initial commercial scale is planned around 100 institutes and 10,000 registered students, with a longer-term path to larger deployments.

## Decisions

1. Use a modular monolith with separately deployable API and background worker processes. Do not introduce microservices or Kubernetes before operational evidence justifies them.
2. Use Node.js 26 LTS, NestJS 12, Fastify 5, Vue 3, TypeScript, PostgreSQL and Prisma ORM 7.
3. Store tenant-owned records in a shared PostgreSQL database initially, with a non-null tenant key and tenant-aware unique constraints.
4. Use PostgreSQL RLS as defence in depth for tenant-owned tables. Set tenant context transaction-locally using `set_config('app.tenant_id', tenant_id, true)`.
5. Resolve the candidate tenant from a verified hostname/domain. Confirm the authenticated user's active membership before authorizing institute data access. Never accept a client-supplied tenant ID as authority.
6. Use a production application DB role that is neither a table owner nor `BYPASSRLS`. Keep migration/owner credentials separate from runtime credentials.
7. Treat object storage, CDN playback, Redis keys, BullMQ jobs, exports, logs and analytics as tenant-scoped resources.

## Consequences

- API services must use a tenant-aware transaction boundary before accessing RLS-protected tables.
- RLS context must be transaction-scoped to avoid leaking tenant context across pooled connections.
- Authorization must check membership status, role and resource scope; RLS does not replace RBAC.
- Cross-tenant access tests are release blockers.
- PostgreSQL can later be partitioned or tenants migrated to separate databases without changing the public tenant model.

## Initial data model

The first migration adds Tenant, User, Membership and Branch. Identity is global; membership is tenant-specific. Branch codes are unique within a tenant, not globally.
