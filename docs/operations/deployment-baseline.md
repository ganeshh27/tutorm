# Deployment baseline

## Initial production shape

Use an India region close to the primary customer base. Keep the application stateless and run at least two API instances behind a managed load balancer for production availability. Run workers separately so queues can scale independently.

Use managed PostgreSQL with a standby/failover option, automated backups and point-in-time recovery. Use managed Redis or a private Redis deployment with persistence appropriate to the queue/cache workload. Put documents and media in object storage; use a CDN/video delivery service rather than serving video from API instances.

## Security and operations gates

- TLS at the edge and between services where supported.
- Secrets manager for database, Redis, signing and provider credentials.
- Runtime DB role separate from migration owner; no `BYPASSRLS`.
- Private database/cache networking and allowlists.
- Database backups plus a tested restore procedure.
- Central logs, metrics, traces, alerting and uptime checks.
- Rate limits and WAF at the edge.
- CI gates for lint/typecheck/build/tests, dependency review and security scanning.
- Deployment health checks, rolling release and rollback procedure.
- Load tests for admissions, attendance, fees and concurrent exam submission.

## Cost control

Begin with a small but redundant app tier and managed database sized for the pilot. Scale API and workers horizontally when CPU, memory, latency or queue lag requires it. Meter storage, video delivery, live participant minutes, WhatsApp/SMS and AI separately; do not offer unlimited media by default.

## Not yet provisioned

This is a target architecture, not evidence of a live cloud environment. No DigitalOcean resources, DNS records, certificates, database or production deployment have been created by this repository change.
