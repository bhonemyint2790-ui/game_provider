# Deployment Report — game-provider

## Deployment topology
- `docker-compose.yml` defines the runtime stack:
  - `postgres` (PostgreSQL 16-alpine)
  - `redis` (Redis 7-alpine)
  - `game-provider` (NestJS API container)
  - Optional developer tools: `pgadmin`, `redis-commander` under the `tools` profile
- The API container is built using [Dockerfile](Dockerfile) with a multi-stage Node 20 build.
- Static game assets are served from `public/` by the API container.

## Container responsibilities
- `postgres`: relational data store for agents, sessions, rounds, transactions, pools, and game settings.
- `redis`: cache and session store for agent tokens, player session balances, free spins state, and optional rate limiting.
- `game-provider`: backend API serving `/api/v1/agent`, `/api/v1/admin`, `/api/vgames`, static assets, and docs.
- `pgadmin` and `redis-commander`: optional operator tooling for debugging.

## Configuration and environment
- Insecure fallback values exist in [docker-compose.yml](docker-compose.yml):
  - `DB_PASSWORD=${DB_PASSWORD:-gamepass123}`
  - `REDIS_PASSWORD=${REDIS_PASSWORD:-redispass123}`
  - `JWT_SECRET=${JWT_SECRET:-your-super-secret-jwt-key-change-in-production}`
  - `WEBHOOK_SECRET=${WEBHOOK_SECRET:-webhook-secret-key}`
- `game-provider` service explicitly configures DB and Redis connection settings.
- The compose stack uses a shared bridge network `game-provider-network`.

## Build characteristics
- `Dockerfile` build stage installs dependencies with `npm ci --include=dev`.
- Production stage runs `npm prune --omit=dev`.
- Production image runs as a non-root `nestjs` user.
- Healthcheck is configured to call `/health` on the API service.

## Deployment concerns
- `docker-compose.yml` mounts `./src:/app/src:ro` and `./public:/app/public:ro` into the API container. This is development-oriented and can override built artifacts in a production container.
- The production stack includes no explicit frontend deployment for `admin/` or `agent-panel/`.
- Insecure default environment values are present in compose and should be eliminated.
- The API is single-replica; scaling requires additional orchestration outside of compose.

## Ports and networking
- Default host ports:
  - PostgreSQL: `${DB_PORT:-5434}:5432`
  - Redis: `${REDIS_PORT:-6379}:6379`
  - API: `${PORT:-3000}:3000`
  - Optional: `pgadmin` `${PGADMIN_PORT:-5050}:80`, `redis-commander` `${REDIS_UI_PORT:-8081}:8081`
- `game-provider` depends on `postgres` and `redis` using `condition: service_healthy`.

## Scaling and production fit
- The current deployment is appropriate for a small single-node test or staging environment.
- PostgreSQL connection pool is configured in [src/database/database.module.ts](src/database/database.module.ts) with `max: 20`.
- Redis usage supports shared state, so API replicas can be scaled if deployment is reworked.
- There is no load balancing, service discovery, or deployment automation defined in the compose manifest.

## Recommendations
- Separate development and production compose manifests or use production-only overrides.
- Remove source code mounts from production deployment.
- Require explicit, non-default environment variables for secrets.
- Deploy admin and agent UI apps separately or add dedicated frontend service definitions.
- Consider managed Postgres/Redis services for production.
- Keep the `/health` endpoint lightweight and ensure the healthcheck matches actual readiness.

## Evidence
- Dockerfile: [Dockerfile](Dockerfile)
- Compose file: [docker-compose.yml](docker-compose.yml)
- Database pooling: [src/database/database.module.ts](src/database/database.module.ts)
- Redis config: [src/redis/redis.module.ts](src/redis/redis.module.ts)
