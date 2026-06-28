# Production Readiness Report — game-provider

## Summary
This report reviews the repository evidence for production readiness. The application has a clear runtime architecture, but several hardening gaps remain.

## Ready elements
- Backend is containerized with a multi-stage `Dockerfile` and production healthcheck.
- Persistent services are defined in `docker-compose.yml` for PostgreSQL and Redis.
- Next.js admin and agent frontends are separately versioned and buildable.
- Static asset serving and API documentation are explicitly configured.
- Health endpoint exists at `/health`.

## Findings requiring remediation
### 1. Secrets and credentials
- Insecure defaults remain in `docker-compose.yml` and `.env`.
- `src/agent/agent.controller.ts` accepts fallback `dev-admin-key`.
- `admin/src/lib/config.ts` hardcodes `ADMIN_KEY = 'dev-admin-key'`.

### 2. CORS and network perimeter
- `src/main.ts` currently allows all origins in the fallback path of CORS.
- Production origin list is partly static and partly environment-driven.

### 3. Request logging
- `src/main.ts` logs request headers, body, and responses.
- `src/logger.middleware.ts` logs all requests.
- This is too verbose for production and may expose secrets.

### 4. Static content exposure
- `ServeStaticModule` serves `public/` on `/` and `/originals`.
- This may expose game assets and debug content without access control.

### 5. Authentication model drift
- `JWT_SECRET` exists in env config, but the backend uses Redis session tokens and not JWT tokens.
- This inconsistency may confuse deployment and security operators.

### 6. Rate limiting
- Redis rate limit helper exists, but there is no evidence it is wired into Nest middleware or guards.

### 7. DB schema handling
- `DB_SYNC` is configurable at runtime in `src/database/database.module.ts`.
- In production, migrations should be used instead of runtime sync.

## Deployment readiness status
- `Partial` — the application can be deployed, but production readiness requires fixes to secrets, authentication, CORS, logging, and deployment defaults.

## Recommended next actions
1. Enforce required production environment variables and remove insecure defaults.
2. Replace `dev-admin-key` fallback and client-side admin login with server-side authentication.
3. Harden CORS by rejecting unknown origins in `src/main.ts`.
4. Disable verbose request/response logging in production.
5. Remove source mounts from production containers and separate dev stack from prod stack.
6. Add monitoring, alerting, and metrics integration.
7. Confirm webhook signature workflow and separate webhook signing secret from operator auth secrets.
