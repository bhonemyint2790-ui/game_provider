# Architecture Analysis — game-provider

## Overview
- Backend: NestJS API in `src/` using `@nestjs/core`, `@nestjs/platform-express`, `@nestjs/typeorm`, `ioredis`, `pg`, and `typeorm`.
- Admin application: Next.js app in `admin/`.
- Agent application: Next.js app in `agent-panel/`.
- Database: PostgreSQL configured in `docker-compose.yml` and `src/database/database.module.ts`.
- Cache/session store: Redis configured in `docker-compose.yml` and `src/redis/redis.module.ts`.
- Static files: served from `public/` via `ServeStaticModule` in `src/app.module.ts` at `/originals` and `/`.

## Backend service boundaries
- `src/main.ts` boots the NestJS app, enables CORS, adds global validation, and configures Swagger docs at `/api/docs`.
- `src/app.module.ts` composes core modules: `DatabaseModule`, `RedisModule`, `HealthModule`, `AgentModule`, `WebhookModule`, `AdminModule`, `GamesModule`, `PoolModule`.
- The app exposes:
  - B2B APIs under `/api/v1/agent`
  - Admin APIs under `/api/v1/admin`
  - Game/player APIs under `/vgames`
  - Health check under `/health`

## Data and state
- PostgreSQL stores persistent entities including agents, sessions, and game state.
- Redis is used for session/caching and includes a rate-limit helper in `src/redis/redis.service.ts` (not currently wired globally).
- `src/health/health.controller.ts` reports Redis connectivity and assumes database connectivity if Nest successfully booted.

## Authentication and secrets
- Operators authenticate with an access token mechanism managed in `src/agent/agent.service.ts`.
- Admin API routes use `x-admin-key` validated in `src/agent/agent.controller.ts`, including a fallback hardcoded value `dev-admin-key`.
- JWT-related configuration is present in `docker-compose.yml` (`JWT_SECRET`) but the runtime backend uses Redis-backed tokens instead.
- Webhook signing uses HMAC with `agent.apiSecret` in `src/webhook/webhook.service.ts`.

## Deployment and runtime
- `Dockerfile` builds a Node 20 Alpine image and includes a production stage that prunes dev dependencies, creates a non-root user, and healthchecks `/health`.
- `docker-compose.yml` defines:
  - `postgres` service with init SQL at `docker/postgres/init.sql`
  - `redis` service with `--requirepass`
  - `game-provider` service for the NestJS backend
  - optional `pgadmin` and `redis-commander` tooling profiles
- The backend container exposes port `3000` and listens on `0.0.0.0`.
- In development compose, source and public folders are mounted into the API container.

## Frontend deployment notes
- `admin/` and `agent-panel/` are Next.js applications built with Node and ported for local dev on ports `3001` and `3002`.
- Both frontends use `NEXT_PUBLIC_API_URL` at build time and default to `http://localhost:3006/api/v1` for local development.
- The admin panel contains client-side login logic and uses a static `ADMIN_KEY` in `admin/src/lib/config.ts`.

## Key architectural risks
- Permissive CORS in `src/main.ts` allows all origins during fallback.
- Client-side authentication in `admin/` and hardcoded dev admin secrets reduce trust boundary.
- Static asset serving from `/` and `/originals` exposes game assets and debug resources without API-level access control.
- `DB_SYNC` runtime toggle in `src/database/database.module.ts` means schema synchronization can accidentally be enabled.
- `docker-compose.yml` contains insecure defaults for credentials and secrets.
