# Production Readiness — game-provider

## Readiness assessment
- Current state: functional NestJS architecture, Redis cache, TypeORM data layer, and browser panels.
- Production readiness rating: **Needs major hardening**.
- Key barriers: insecure defaults, weak admin authentication, permissive CORS, missing global rate limits, and development-focused container deployment.

## Readiness categories

### 1) Configuration and secrets
- `DB_PASSWORD`, `REDIS_PASSWORD`, `JWT_SECRET`, and `WEBHOOK_SECRET` have insecure defaults in [docker-compose.yml](docker-compose.yml).
- `DB_SYNC` and `DB_SSL` defaults in [src/database/database.module.ts](src/database/database.module.ts) allow runtime behavior changes that are unsafe for production.
- This setup is not safe for production without a strict secrets policy.

### 2) Authentication and access control
- Admin panel login uses hardcoded browser-side credentials in [admin/src/app/login/page.tsx](admin/src/app/login/page.tsx).
- Admin panel middleware trusts cookie `admin_token` in [admin/middleware.ts](admin/middleware.ts).
- Admin API routes rely on `x-admin-key` with fallback `dev-admin-key` in [src/agent/agent.controller.ts](src/agent/agent.controller.ts).
- Agent B2B auth uses Redis-backed access tokens in [src/agent/agent.service.ts](src/agent/agent.service.ts), which is stronger, but the admin surface remains weaker.

### 3) Network security and request hardening
- CORS is effectively permissive in [src/main.ts](src/main.ts).
- Request and response bodies are logged in [src/main.ts](src/main.ts) and [src/logger.middleware.ts](src/logger.middleware.ts).
- There is no enforcement of rate limiting despite helper support in [src/redis/redis.service.ts](src/redis/redis.service.ts).

### 4) Deployment readiness
- Dockerfile is multi-stage and prunes dev dependencies, which is positive.
- `docker-compose.yml` mounts source code into the API container, which is suitable for development but unacceptable for hardened production.
- `game-provider` service depends on `postgres` and `redis` healthchecks, which is positive.
- There is no production deployment manifest for `admin/` or `agent-panel/` in the root compose stack.

### 5) Monitoring and observability
- API exposes Swagger at `/api/docs` and health checks through `/health`.
- Current debug logging is too verbose for production and may leak sensitive data.
- Metrics and structured observability are not present.

## Immediate production hardening tasks
1. Enforce required environment variables for secrets and fail startup if missing.
2. Remove all insecure defaults from `docker-compose.yml` and runtime config.
3. Replace browser-only admin login with server-side authentication backed by a secure session store.
4. Remove `dev-admin-key` fallback from admin API routes.
5. Harden CORS origin validation in [src/main.ts](src/main.ts).
6. Add a global Redis-backed rate limiting middleware using [src/redis/redis.service.ts](src/redis/redis.service.ts).
7. Reduce logging verbosity in production and redact sensitive headers/body fields.
8. Use a production container configuration without source mounts and with immutable built artifacts.

## Recommended readiness goals before production
- Secrets: all critical credentials provided externally and not hardcoded.
- Access control: admin and API authorization validated server-side.
- Network security: CORS restricted and sensitive data removed from logs.
- Resilience: healthchecks, retries, and rate limiting enabled.
- Deployment: separate dev and prod compose profiles, no dev-only mounts in prod.

## Evidence summary
- Admin login code: [admin/src/app/login/page.tsx](admin/src/app/login/page.tsx)
- Admin middleware: [admin/middleware.ts](admin/middleware.ts)
- Admin API key fallback: [src/agent/agent.controller.ts](src/agent/agent.controller.ts)
- CORS and logging: [src/main.ts](src/main.ts)
- Redis helper not wired: [src/redis/redis.service.ts](src/redis/redis.service.ts)
- Insecure deployment defaults: [docker-compose.yml](docker-compose.yml)
