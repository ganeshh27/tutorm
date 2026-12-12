# FasterHost VPS deployment (initial staging)

This guide targets a single Ubuntu 24.04 VPS with Docker Compose. It is for development/staging and a limited pilot, not a high-availability production architecture.

## VPS selection

Suggested initial specification: 2 vCPU, 4 GB RAM, 40 GB NVMe or better, Mumbai region if available. Confirm the exact plan, monthly billing, renewal price, backup price and cancellation terms at checkout; provider offers can change.

## 1. Prepare the server

1. Purchase the monthly VPS plan and select Ubuntu 24.04 LTS.
2. Attach a static public IPv4 address if offered.
3. Create a non-root sudo user and use SSH keys.
4. Update packages: `sudo apt update && sudo apt upgrade -y`.
5. Configure the firewall to allow SSH, HTTP and HTTPS only:
   - `sudo ufw allow OpenSSH`
   - `sudo ufw allow 80/tcp`
   - `sudo ufw allow 443/tcp`
   - `sudo ufw allow 443/udp`
   - `sudo ufw enable`
6. Install Docker Engine and the Docker Compose plugin from Docker's official Ubuntu repository. Do not expose ports 3000, 5432 or 6379 to the public internet.

## 2. Point your domain

Create an A record for the app hostname (for example, `app.example.com`) pointing to the VPS IPv4 address. Allow DNS propagation. Caddy obtains and renews the TLS certificate after ports 80/443 are reachable.

## 3. Deploy code

On the VPS, install Git and clone the repository. Until the initial code PR is merged, check out the feature branch:

```bash
git clone https://github.com/ganeshh27/tutorm.git
cd tutorm
git checkout feat/foundation-monorepo
```

Copy the environment template and create strong, separate passwords:

```bash
cp .env.production.example .env.production
chmod 600 .env.production
openssl rand -hex 32
```

Generate separate random hex values for the PostgreSQL bootstrap, application, migration and Redis passwords. Put each value into its corresponding environment variable and connection string. Set `DOMAIN` and `CORS_ORIGINS` to your real hostname. Do not commit or share the filled `.env.production` file.

## 4. Deploy

```bash
chmod +x scripts/deploy-vps.sh
./scripts/deploy-vps.sh
```

The script validates Compose, builds the API/web/worker images, applies Prisma migrations using the dedicated `tutorm_migrator` role, then starts the services. Caddy serves the Vue app and proxies `/api/*` to NestJS. PostgreSQL and Redis are not published on host ports.

The PostgreSQL init script creates a non-owner, `NOBYPASSRLS` runtime role. This is important: the API must not connect using the PostgreSQL bootstrap/superuser credentials. The init script executes only when the database volume is first created. If an existing database volume is reused, manage roles and grants manually; do not delete the volume just to rerun initialization.

## 5. Verify

```bash
docker compose --env-file .env.production -f compose.production.yaml ps
docker compose --env-file .env.production -f compose.production.yaml logs -f api
curl -fsS https://YOUR_APP_HOSTNAME/api/v1/health/ready
```

Check the Caddy logs if the certificate is not issued. Confirm your DNS A record points to the VPS and inbound TCP ports 80 and 443 are open.

## 6. Backups and maintenance

- Configure encrypted daily PostgreSQL backups to storage outside this VPS; keep multiple days of retention.
- Test restore to a clean database before importing any real data.
- Back up uploaded files separately if object storage is added.
- Monitor disk usage, memory, CPU, TLS renewal, HTTP health and database availability.
- Apply OS/security updates regularly.
- Keep a copy of `.env.production` in a secure password manager or secrets vault, not in Git.

## Current application limitations

At this milestone the repository has an app shell, health checks and the initial tenant schema only. Authentication, verified tenant resolution, complete authorization, tenant-aware transaction middleware and institute workflows are not finished. Do not store real student, parent, payment or examination records on this staging deployment yet.

## Availability note

A single VPS is a single point of failure. Container restart policies and backups help recovery but do not provide automatic failover or a 99.9% end-to-end availability guarantee.
