# Security Report — game-provider

## Scope
- Codebase scanned: NestJS API (`src/`), Admin panel (`admin/`), Agent panel (`agent-panel/`), static tool code, Docker configuration.

## Critical findings

### 1) Insecure default credentials and secrets
- `DB_PASSWORD` defaults to `gamepass123` in [src/database/database.module.ts](src/database/database.module.ts).
- `REDIS_PASSWORD` defaults to `redispass123` in [src/redis/redis.module.ts](src/redis/redis.module.ts).
- `ADMIN_KEY` validation allows fallback to hardcoded `dev-admin-key` in [src/agent/agent.controller.ts](src/agent/agent.controller.ts).
- `JWT_SECRET` and `WEBHOOK_SECRET` have insecure defaults in [docker-compose.yml](docker-compose.yml).
- Demo tool includes hardcoded agent credentials in [bet-simulator/src/app/page.tsx](bet-simulator/src/app/page.tsx).

### 2) Weak admin panel authentication
- Admin login is implemented entirely in the browser in [admin/src/app/login/page.tsx](admin/src/app/login/page.tsx).
- The admin panel middleware trusts a cookie value `admin_token=admin-authenticated` in [admin/middleware.ts](admin/middleware.ts).
- This approach is vulnerable to cookie injection and client-side bypass.

### 3) Permissive CORS and excessive request logging
- [src/main.ts](src/main.ts) allows all origins in the fallback branch of `app.enableCors(...)` by calling `callback(null, true)` even after blocking an untrusted origin.
- Request and response bodies are logged at runtime in [src/main.ts](src/main.ts) and every API route is logged in [src/logger.middleware.ts](src/logger.middleware.ts).
- Sensitive headers and payloads may be recorded in logs.

### 4) Token handling mismatch
- The application sets `JWT_SECRET` in Docker compose, but authentication uses Redis-backed random access tokens, not JWT.
- Access tokens are generated and validated in [src/agent/agent.service.ts](src/agent/agent.service.ts) and stored under keys like `agent:token:{token}`.
- This mismatch creates configuration drift and may mislead operators.

### 5) Rate limiting is not enforced globally
- Redis rate limit helper exists in [src/redis/redis.service.ts](src/redis/redis.service.ts) but is not wired into global middleware or controller guards.
- There is no evidence of per-IP or API throttling in the current NestJS pipeline.

### 6) Webhook signing assumptions
- Webhook requests are signed using HMAC-SHA256 with `agent.apiSecret` in [src/webhook/webhook.service.ts](src/webhook/webhook.service.ts).
- The same secret is used for both operator API auth and webhook signing; this requires precise operator-side handling and secret management.

## Medium findings

### 7) Admin key-only authorization perimeter
- Several administrative routes in [src/agent/agent.controller.ts](src/agent/agent.controller.ts) depend solely on `x-admin-key`.
- There is no multi-factor protection, no rotation enforcement, and a dangerous fallback to `dev-admin-key`.

### 8) Static asset exposure and root serving
- `ServeStaticModule` in [src/app.module.ts](src/app.module.ts) serves `public/` from root path `/` and `/originals`, which may expose static game assets and debug files without additional access control.

## Low/observational findings

### 9) Database synchronization risks
- `DB_SYNC` can be enabled through environment variables at runtime in [src/database/database.module.ts](src/database/database.module.ts).
- Enabling schema synchronization in production may cause unintended schema drift.

### 10) Development-oriented deployment defaults
- The root `docker-compose.yml` mounts source code into the API container for development while the production image is intended to run built artifacts.
- This setup may mask runtime issues and is not safe for a hardened production container.

## Recommendations
- Remove insecure default secrets and require explicit environment values for `DB_PASSWORD`, `REDIS_PASSWORD`, `ADMIN_KEY`, `JWT_SECRET`, and `WEBHOOK_SECRET`.
- Eliminate `dev-admin-key` fallback and require a secure admin access mechanism.
- Replace client-side admin login with server-side session authentication or OAuth.
- Harden CORS by returning `callback(new Error('Not allowed by CORS'))` for blocked origins and restricting the origin list in production.
- Remove or redact sensitive request/response logging in production.
- Wire `RedisService.checkRateLimit()` into a global middleware or guard to enforce per-IP throttling.
- Align token/auth configuration: remove unused JWT defaults or implement JWT properly.
- Confirm webhook signature expectations with operators and use separate signing secrets if possible.
- Avoid serving arbitrary static assets under root unless explicitly required.
- Disable TypeORM sync in production and use migrations for schema evolution.
