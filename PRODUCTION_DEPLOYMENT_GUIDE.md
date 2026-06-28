# Production Deployment Guide — game-provider

## Purpose
This guide describes the evidence-based production deployment strategy for `game-provider` using the repository configuration and code.

## Required services
1. PostgreSQL
2. Redis
3. Game Provider API (NestJS)
4. Admin Next.js app
5. Agent Next.js app
6. Optional tooling: pgAdmin, Redis Commander

## Deployment topology
- Backend API: single NestJS service built from `Dockerfile`, exposed on port `3000`.
- Database: PostgreSQL running on a separate host or container, configured in `docker-compose.yml`.
- Cache/session store: Redis running separately, configured in `docker-compose.yml`.
- Static game assets: served from `public/` by the NestJS API at `/originals` and `/`.
- Frontend builds: `admin/` and `agent-panel/` produce separate production Next.js apps.

## Environment variables
The backend uses these environment variables:
- `NODE_ENV` (production)
- `PORT` (default `3000`)
- `API_URL`
- `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`
- `DB_SYNC` (`false` by default in production)
- `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD`
- `JWT_SECRET`
- `WEBHOOK_SECRET`
- `ADMIN_URL`, `AGENT_URL` (for CORS allow list)

Source references:
- `docker-compose.yml`
- `src/database/database.module.ts`
- `src/redis/redis.module.ts`
- `src/main.ts`

## Build steps
### Backend
1. Build all dependencies and application in the `Dockerfile` base stage.
2. Use production target `production` to prune dev dependencies.
3. Confirm build output contains `dist/src/main.js`.
4. Run container with non-root user `nestjs`.

### Admin frontend
1. From `admin/`, run `npm install`.
2. Build with `npm run build`.
3. Deploy or serve the built Next.js app on port `3001`.

### Agent frontend
1. From `agent-panel/`, run `npm install`.
2. Build with `npm run build`.
3. Deploy or serve the built Next.js app on port `3002`.

## Networking and proxying
- The API listens on `0.0.0.0` and should be fronted by a reverse proxy or load balancer.
- Enable HTTPS/TLS on the proxy layer.
- Publish frontend URLs separately, or proxy them through a secure web gateway.
- Configure CORS origin allowlist through `process.env.ADMIN_URL` and `process.env.AGENT_URL` in `src/main.ts`.

## Security hardening
- Do not use Docker Compose defaults for secrets. Set strong values for `DB_PASSWORD`, `REDIS_PASSWORD`, `JWT_SECRET`, `WEBHOOK_SECRET`, and `ADMIN_KEY`.
- Remove or disable `dev-admin-key` fallback in `src/agent/agent.controller.ts`.
- Harden CORS in `src/main.ts` by rejecting untrusted origins rather than allowing all.
- Disable or reduce request/response body logging in production; the code in `src/main.ts` logs full headers and bodies.
- Avoid mounting source code into the production API container.
- Ensure `DB_SYNC=false` in production to avoid runtime schema drift.

## Health and readiness
- Backend exposes `/health`.
- Health implementation verifies Redis connectivity and assumes DB connectivity if app is running.
- Docker healthcheck on the production image queries `/health` every 30 seconds.

## Monitoring and observability
- No repository evidence of external monitoring or metrics integration.
- Recommend adding:
  - request/response metrics
  - error tracking
  - uptime/health monitoring
  - log aggregation with redaction

## Operational notes
- Use `docker-compose --profile tools up -d` only for non-production tooling.
- Do not deploy `pgadmin` or `redis-commander` on public production networks.
- Validate frontends build against the target API URL at build time due to `NEXT_PUBLIC_API_URL` usage in `admin/src/lib/config.ts` and `agent-panel/src/lib/config.ts`.
