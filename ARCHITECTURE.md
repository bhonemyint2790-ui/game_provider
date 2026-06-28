# Game Provider — Architecture Audit

## Summary
- Repository: `game-provider`
- Core system: NestJS API backend, separate Next.js admin and agent control panels, static game assets in `public/`, PostgreSQL data store, Redis cache/session store.
- Runtime modes: Local balance mode for internal session management, remote balance mode for operator webhook integration.

## Core architecture
- API entrypoint: [src/main.ts](src/main.ts)
- Application module composition: [src/app.module.ts](src/app.module.ts)
  - `ConfigModule` loads `.env`
  - `DatabaseModule` manages PostgreSQL via TypeORM
  - `RedisModule` provides global Redis caching and lock helpers
  - `AgentModule` exposes B2B operator API and session creation
  - `WebhookModule` handles remote operator callbacks and outbound webhook calls
  - `AdminModule` exposes administrative endpoints
  - `GamesModule` exposes game session and spin endpoints
  - `PoolModule` contains agent liquidity and payout/risk management
  - `ServeStaticModule` serves static frontend assets and game files from `public/`

## Primary data stores
- PostgreSQL via TypeORM entities defined in [src/database/database.module.ts](src/database/database.module.ts)
  - Registered entities: `Agent`, `AgentTransaction`, `AgentGameSettings`, `AgentPool`, `PoolTransaction`, `GameSession`, `GameRound`, `Transaction`, `GameSettings`
- Redis via `ioredis` in [src/redis/redis.service.ts](src/redis/redis.service.ts)
  - Used for agent session tokens, player session cache, free spin state, rate limiting helper, distributed locks.

## Authentication and authorization
- B2B API authentication: agents authenticate with `apiKey` + `apiSecret` in [src/agent/agent.service.ts](src/agent/agent.service.ts).
  - Secrets are hashed before comparison.
  - Successful authentication creates a random SHA256 access token stored in Redis under `agent:token:{token}`.
- Admin API protection: `x-admin-key` header is validated in [src/agent/agent.controller.ts](src/agent/agent.controller.ts), with fallback to hardcoded `dev-admin-key`.
- Admin panel auth: client-side login logic is implemented in [admin/src/app/login/page.tsx](admin/src/app/login/page.tsx), and access is gated by cookie checks in [admin/middleware.ts](admin/middleware.ts).
- Agent panel auth: cookie-based gating is implemented in [agent-panel/middleware.ts](agent-panel/middleware.ts).

## Game request flow
1. Operator authenticates and creates a game session via [src/agent/agent.service.ts](src/agent/agent.service.ts).
2. The game frontend loads session and config through [src/games/games.controller.ts](src/games/games.controller.ts) (`/:token/session`, `/:token/info`, `/:token/config`).
3. Balance is sourced from:
   - local cache (`session.cachedBalance`) when `agent.balanceCallbackUrl` is absent
   - remote webhook `balance` callback when configured (via [src/webhook/webhook.service.ts](src/webhook/webhook.service.ts))
4. Each spin uses [src/games/games.controller.ts](src/games/games.controller.ts) to:
   - validate agent spin credits
   - optionally validate local balance
   - create a pending round
   - issue debit via webhook or local transaction
   - compute spin result using `slotEngine`
   - issue credit via webhook or local transaction
   - update pool state with `PoolService`
   - return response formatted for legacy slot frontend expectations

## Pool and risk management
- Pool logic is implemented in [src/services/pool.service.ts](src/services/pool.service.ts)
  - Tracks agent pool balance, bet volume, payouts, win phase, and limits
  - Uses pessimistic locking on pool rows during spin processing
  - Adjusts `winChance` and `maxMultiplier` based on pool phase
  - Stores pool transactions and phase changes in PostgreSQL

## Integration points
- Remote operator webhooks: `balance`, `debit`, `credit` callbacks in [src/webhook/webhook.service.ts](src/webhook/webhook.service.ts)
  - Requests are HMAC-signed with `agent.apiSecret`.
  - Uses `fetch` with a 10-second abort timeout.
- Admin configuration: dynamic game settings loaded from DB in [src/admin/game-settings.service.ts](src/admin/game-settings.service.ts)
- Static games: served from `public/` via Nest static middleware and also available under root path.

## Build and runtime technology
- Backend: NestJS 10, TypeORM 0.3.x, PostgreSQL driver `pg`, `ioredis`.
- Frontend: Next.js 16 + React 19 for `admin/` and `agent-panel/`.
- Docker build: multi-stage Dockerfile in [Dockerfile](Dockerfile), production image prunes dev deps.
- Compose stack: PostgreSQL, Redis, API, optional pgAdmin, optional Redis Commander.

## Observations
- The API uses an explicit CORS callback in [src/main.ts](src/main.ts) and currently permits all origins when a request origin is not explicitly allowed.
- Request/response debug logging is enabled in [src/main.ts](src/main.ts) and [src/logger.middleware.ts](src/logger.middleware.ts).
- Admin and agent panels are built separately and are not included as services in the root `docker-compose.yml`.
- TypeORM synchronization can be enabled via `DB_SYNC=true`; production should avoid this due to schema drift risk.
