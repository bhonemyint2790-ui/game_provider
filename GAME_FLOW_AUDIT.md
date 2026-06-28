# Game Flow Audit

## Objective
Trace the full player spin lifecycle from bet submission through settlement and pool recording. Identify exact code paths and consistency gaps in the flow.

## Flow overview
The primary game flow begins in `src/games/games.controller.ts` at `GamesController.spin()` and touches:
- `src/games/games.controller.ts`: session validation, round lifecycle, local/remote wallet handling, agent credit consumption, slot engine execution
- `src/webhook/webhook.service.ts`: remote debit/credit webhook orchestration
- `src/services/pool.service.ts`: pool payout checks and transactional pool updates
- `src/database/entities/*`: session, round, transaction, agent, pool entities

## Execution path
### 1. Authentication and session validation
- `spin(@Param('token') token, @Body() body, @Res() res)` begins by calling `getSessionFromToken(token)`.
- This loads `GameSession` from the database, joins `agent`, checks `SessionStatus.ACTIVE`, and expiry.
- If invalid, the request is rejected with `Invalid session`.

### 2. Bet parameters and mode selection
- The controller parses `betamount`, `numline`, and `cpl` from request body.
- Calculates `totalBet` based on game type:
  - `243 Ways` or similar: `betAmount * cpl`
  - Line-based games: `betAmount * numLines * cpl`
- Determines whether to use remote webhooks via `hasRemoteWebhooks(session.agent)`.

### 3. Agent spin-credit validation
- If the session has an agent, `agentRepository.findOne()` confirms the agent and checks `spinCredits >= 1`.
- Zero spin credits blocks the spin before any wallet processing.

### 4. Local vs remote wallet validation
- Local mode verifies `session.cachedBalance >= totalBet` and returns a low-balance error if not.
- Remote mode does not pre-check local balance; real validation is delegated to the operator webhook.

### 5. Pending round creation
- Creates a new `GameRound` with `RoundStatus.PENDING` and saves it immediately.
- This round is the anchor for the spin and later settlement.

### 6. Wallet deduction
#### Local mode
- Creates a `Transaction` with `TransactionType.DEBIT`, `status=SUCCESS`.
- Deducts `totalBet` from `session.cachedBalance` and saves the session.
- Decrements the agent’s `spinCredits` and saves the agent.

#### Remote mode
- Calls `WebhookService.debit()` with `sessionToken`, `playerId`, `roundId`, `amount`, and `gameCode`.
- `WebhookService.debit()` creates a pending `Transaction`, sends the operator webhook, and updates transaction status based on the response.
- If the debit succeeds, it updates Redis session balance, then the controller updates `session.cachedBalance` and saves the session.
- Agent spin credits are decremented only after debit confirmation.

### 7. Agent configuration and pool check
- Retrieves game-specific config from `AgentGameSettings` via `getAgentEffectiveConfig()`.
- Calls `poolService.checkPayoutLimits(session.agent.id, totalBet, cpl)` if the agent has a pool.
- `checkPayoutLimits()` calculates the effective win chance and max multiplier based on `AgentPool` state and current phase.
- The pool check never blocks the spin (`canPay=true`) and only adjusts probabilities.

### 8. Spin engine execution
- Calls `slotEngine.spinPredefined(config, betAmount, cpl, { rtp, winChance, maxPayout, phase })`.
- The returned `spinResult` contains `totalWin`, `iconData`, `winLines`, etc.
- Promotion constraints are applied after the spin result: promotional multipliers and maximum win per spin.

### 9. Round settlement
- Updates the `GameRound` with `winAmount`, `resultData`, `gridSymbols`, `status=COMPLETED`, and `completedAt`.
- Saves the round.

### 10. Credit payout
#### Local mode
- Creates a `Transaction` type `CREDIT`, `status=SUCCESS`.
- Increases `session.cachedBalance` by `spinResult.totalWin` and saves the session.

#### Remote mode
- Calls `WebhookService.credit()`.
- Creates a pending credit `Transaction` record and sends the operator webhook.
- If the webhook succeeds, updates Redis balance and then updates `session.cachedBalance` in DB.
- If it fails, the controller logs the error and returns the win result anyway.

### 11. Pool update
- If the agent has a pool, `poolService.processSpin()` is called after settlement.
- `processSpin()` uses a DB transaction and pessimistic lock on the agent's pool row.
- It applies bet entry and payout exit atomically, updates pool stats, and writes `PoolTransaction` entries.
- If pool processing fails, the error is logged but the spin result is still returned to the client.

### 12. Response formatting
- Builds a response payload containing updated `credit`, line results, icons, feature data, and user-facing message.
- Returns `success: true` even if non-critical pool or credit logging errors occurred.

## Observed weak points in the flow
### Inconsistent wallet/round transaction ordering
- A `GameRound` is persisted before debit success is known.
- In remote mode, the round can remain `COMPLETED` even if credit fails.
- There is no rollback or dispute flag for partial failures.

### Pool update is best-effort
- `processSpin()` is invoked after the round is completed.
- If pool update fails, there is no automatic retry or reconciliation path.
- This decoupling means the returned game result may not reflect the agent's actual pool state.

### Missing atomicity across subsystems
- No single transaction spans session debit, round creation, credit settlement, and pool update.
- This leaves open gaps where one subsystem succeeds and another fails.

### Remote webhook dependency without reconciliation
- The game server trusts webhook response balance updates but does not persist external operation IDs beyond `transactionId`.
- There is no background reconciliation to compare operator balance with local cache.

### Session and replay vulnerability
- The session token controls the entire spin flow.
- No request nonce, no `roundId` lock, and no rate-limiter enforcement in `spin()`.
- This makes repeated or replayed requests dangerous.

## Critical flow trace: Player Bet → Wallet Deduction → Game Round → Settlement → Webhook → Agent Commission → Pool Update
1. Player submits a spin request with `token`, `betamount`, `numline`, `cpl`.
2. `spin()` authenticates the session and confirms active status.
3. The controller computes `totalBet`.
4. A pending `GameRound` is created and saved.
5. Wallet deduction occurs:
   - Local: create debit transaction, deduct `cachedBalance`.
   - Remote: create pending webhook transaction, call operator debit, update Redis balance.
6. Agent spin credit is decremented after debit confirmation.
7. Agent config and pool limits are retrieved.
8. `slotEngine.spinPredefined()` resolves the game outcome.
9. `GameRound` is updated to `COMPLETED` with the result.
10. If `totalWin > 0`, credit is applied:
   - Local: credit transaction and balance update.
   - Remote: credit webhook transaction and operator call.
11. Pool update is processed via `poolService.processSpin()`.
12. Final response is returned to the client.

## Recommendation highlights
- Enforce a stronger transactional boundary around the spin lifecycle.
- Use session-level or round-level locking to prevent concurrent execution.
- Make pool processing a required step or add repair/retry behavior if it fails.
- Mark partial failure cases clearly rather than returning a successful game result.
- Add rate limiting and replay protection inside `spin()`.

*Based on `src/games/games.controller.ts`, `src/webhook/webhook.service.ts`, and `src/services/pool.service.ts`.*
