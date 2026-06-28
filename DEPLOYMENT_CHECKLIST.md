# Deployment Checklist — game-provider

## Infrastructure
- [ ] Provision PostgreSQL and Redis instances.
- [ ] Secure Redis with a strong password and disable unauthenticated access.
- [ ] Configure TLS/HTTPS at the reverse proxy/load balancer.
- [ ] Ensure network segmentation between frontend, backend, database, and cache.

## Secrets
- [ ] Set `DB_PASSWORD` to a strong value.
- [ ] Set `REDIS_PASSWORD` to a strong value.
- [ ] Set `JWT_SECRET` to a strong secret if JWT is used; otherwise remove the config if unused.
- [ ] Set `WEBHOOK_SECRET` to a strong secret.
- [ ] Set `ADMIN_KEY` to a strong, rotated secret and remove `dev-admin-key` fallback.

## Backend deployment
- [ ] Build `game-provider` using `Dockerfile` production stage.
- [ ] Verify `dist/src/main.js` exists in the production image.
- [ ] Confirm `PORT` is configured and the container listens on `0.0.0.0`.
- [ ] Ensure `/health` responds successfully.
- [ ] Avoid mounting source code into the production container.

## Configuration
- [ ] Set `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_NAME` correctly.
- [ ] Set `REDIS_HOST`, `REDIS_PORT` correctly.
- [ ] Set `API_URL` to the public backend URL.
- [ ] Set `ADMIN_URL` and `AGENT_URL` for production CORS allow list.
- [ ] Set `DB_SYNC=false` in production.
- [ ] Confirm `DB_SSL` if connecting to managed or remote database.

## Frontend deployment
- [ ] Build `admin/` with `npm run build`.
- [ ] Build `agent-panel/` with `npm run build`.
- [ ] Ensure `NEXT_PUBLIC_API_URL` points at the production backend API.
- [ ] Verify admin and agent UIs can access the API endpoints.

## Security hardening
- [ ] Remove or disable verbose request/response logging in `src/main.ts` for production.
- [ ] Harden CORS origin validation in `src/main.ts`.
- [ ] Confirm `ServeStaticModule` usage does not expose unintended assets.
- [ ] Validate webhook signing and callback URL handling in `src/webhook`.
- [ ] Enable rate limiting or request throttling.

## Post-deployment verification
- [ ] Test `/health` and API docs at `/api/docs`.
- [ ] Verify admin endpoints require secure admin authorization.
- [ ] Verify agent auth workflow and token validation.
- [ ] Confirm PostgreSQL and Redis services are healthy.
- [ ] Check logs for any startup warnings or secret exposure.
