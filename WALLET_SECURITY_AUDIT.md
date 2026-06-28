# Wallet Security Audit

## Overview
This audit maps wallet-related state and transaction handling for the game-provider backend. It focuses on local balance mode, remote webhook debit/credit mode, Redis cache, session state, transaction logging, and the exact paths that can lead to inconsistent wallet state or double-spend.

## Relevant code areas
- `src/games/games.controller.ts` → `spin()`
- `src/webhook/webhook.service.ts` → `debit()`, `credit()`, `getBalance()`
- `src/database/entities/game-session.entity.ts` → `cachedBalance`
- `src/database/entities/transaction.entity.ts` → `Transaction`
- `src/redis/redis.service.ts` → `cacheSession()`, `updateSessionBalance()`
- `src/agent/agent.service.ts` → spin credit consumption logic

## Wallet models in the codebase
- `GameSession.cachedBalance` in the database: primary player wallet state for local mode.
- Redis session cache: replica of session balance and lightweight session metadata.
- `Transaction` entity: records debit/credit events, with `PENDING`, `SUCCESS`, `FAILED`, `TIMEOUT` statuses.
- `Agent.spinCredits`: separate agent-level spin quota used as a secondary gating mechanism.
- Remote balance mode depends on agent webhook responses and Redis balance updates.

## Player bet flow
### Local mode
1. `GamesController.spin()` loads session and resolves local mode by `hasRemoteWebhooks()`.
2. It validates `session.cachedBalance` against `totalBet`.
3. Creates a `GameRound` with `RoundStatus.PENDING`.
4. Creates a local `Transaction` of type `DEBIT` with `SUCCESS` status.
5. Deducts `totalBet` from `session.cachedBalance` and saves the session.
6. Consumes one agent spin credit via `AgentRepository.save()`.

### Remote mode
1. `GamesController.spin()` loads session and confirms remote webhook mode.
2. Creates a pending `GameRound`.
3. Calls `WebhookService.debit()`.
4. `WebhookService.debit()` creates a pending `Transaction` record.
5. Sends webhook to `agent.debitCallbackUrl` with HMAC signature.
6. On webhook success, updates `Transaction` to `SUCCESS` and updates Redis session balance.
7. Back in `spin()`, updates `session.cachedBalance` from the webhook response and saves the session.
8. Consumes one agent spin credit after confirmed debit.

## Key vulnerabilities and risks
### 1. Cached balance inconsistency
- `session.cachedBalance` and Redis session cache are parallel state stores.
- Remote mode updates Redis via `redisService.updateSessionBalance()` and updates DB session separately.
- If webhook succeeds but session DB save fails, or vice versa, wallet state can drift.
- In local mode, only DB cached balance is updated; the Redis cache may become stale if it was previously used.

### 2. No atomic transaction around round creation + debit + session update
- `spin()` creates a `GameRound` before external debit, then separately updates `session.cachedBalance`.
- If the process crashes after debit success but before session save, the player may be charged without reflected balance change in DB.
- No DB transaction groups `GameRound`, `Transaction`, and `GameSession` updates.

### 3. Race conditions / concurrent requests
- No session-level lock or database row lock is acquired before reading/updating `session.cachedBalance`.
- Concurrent spin requests with the same `sessionToken` can cause: duplicate debit attempts, inconsistent balance checks, and double-spend.
- Remote mode relies on webhook provider accuracy, but local mode is especially vulnerable to overlapping in-flight requests.

### 4. Idempotency and replay protection gaps
- `WebhookService.debit()`/`credit()` generate a new `transactionId` per call (`tx_${randomBytes(16).toString('hex')}`).
- There is no deterministic webhook idempotency key based on `roundId` or request payload.
- If the operator webhook is retried or the caller retries due to a timeout, duplicate debit/credit transactions may occur.
- The pending transaction record is not keyed to the external webhook response for deduplication.

### 5. Incomplete failure handling after remote webhook errors
- Debit failures cancel the round and return an error.
- Credit failures are logged but do not roll back the completed round.
- A credit webhook `FAILED` state can leave the player visually winning while the operator balance remains unchanged.
- There is no compensating transaction or reversal mechanism for partial failures.

### 6. Session hijacking and token exposure
- The game session is authorized by bearer session token passed via URL (`:token/spin`).
- There is no binding to IP address or user-agent.
- Session tokens can be reused until expiration or status change.
- `GameSession` status is only checked at request time; if the token leaks, an attacker can play until expiry.

### 7. Unvalidated client inputs
- `betamount`, `numline`, and `cpl` are parsed but not sanitized for negative/zero values.
- `totalBet` is computed from those values but there is no explicit range enforcement in `spin()`.
- This can allow malformed bets or numeric overflow if a crafted payload is sent.

### 8. Agent credit consumption is only eventually consistent
- Agent spin credits are decremented after remote debit success, but the transaction save is fire-and-forget.
- If the agent transaction save fails, the spin credit may be consumed without audit trail.
- No rollback is attempted if later steps fail after credits are decremented.

## Recommendations
1. Introduce a session-level lock before processing a spin, using Redis or DB row lock.
2. Use DB transactions around: round creation, debit/credit transaction save, `GameSession` balance update, and optional pool update.
3. Add deterministic webhook idempotency using `roundId` or a dedicated `webhookRequestId`.
4. Keep single source of truth for wallet state; make Redis cache a volatile read-through cache, not the authoritative ledger.
5. Enforce strict numeric validation for `betamount`, `numline`, `cpl`, and `totalBet`.
6. Add a stronger session token policy: short-lived tokens, token rotation, explicit invalidation, and optional binding to client metadata.
7. Treat remote credit failure as a first-class inconsistency case: mark the round unresolved and provide reconciliation steps.
8. Consider adding a transaction log for successful/failed credit consumption and a reconciliation job for mismatches.

## Findings summary
- Primary risk: wallet state is split across DB and Redis without atomic synchronization.
- Secondary risk: concurrent spins and webhook retries can lead to duplicate debits or lost balance updates.
- Remote webhook mode has important defense gaps in idempotency and error recovery.
- Session tokens in URLs with no additional binding are a moderate to high risk for session hijacking.

*This audit is based on the current `src/games/games.controller.ts`, `src/webhook/webhook.service.ts`, and `src/redis/redis.service.ts` implementation.*
