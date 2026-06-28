# Pool Risk Analysis

## Purpose
Analyze the agent pool implementation and identify risks in payout limits, pool phase control, transactional consistency, and potential manipulation.

## Relevant code areas
- `src/services/pool.service.ts`
- `src/database/entities/agent-pool.entity.ts`
- `src/database/entities/pool-transaction.entity.ts`
- `src/games/games.controller.ts` → `poolService.checkPayoutLimits()` and `poolService.processSpin()`

## Pool architecture
- Each `AgentPool` tracks a liquidity pool for one agent.
- The pool balance changes on every spin via bets and prizes.
- Pool risk controls include:
  - `maxRiskPercent`
  - `maxAbsolutePayout`
  - `minPoolForPlay`
  - phase-based `winChance` and `maxMultiplier`
- The service records all pool movement in `PoolTransaction`.

## How pool limits are applied
### Pre-spin check
- `checkPayoutLimits(agentId, bet, cpl)` computes:
  - `poolLimit = pool.balance * maxRiskPercent / 100`
  - `absoluteLimit = maxAbsolutePayout`
  - `maxPayout = min(poolLimit, absoluteLimit)`
  - `maxMultiplierFromPool = floor(maxPayout / totalBet)`
  - `effectiveMaxMultiplier = min(maxMultiplierFromPool, phase.maxMultiplier)`
- Adjusts `effectiveWinChance` based on pool balance and multiplier.
- Crucially, it never blocks play: `canPay` is always `true`.
- For empty or low pools, win chance is forced near zero, but spins still execute.

### Spin processing
- `processSpin()` is called after the spin result is calculated.
- It uses a TypeORM transaction and pessimistic write lock on the agent pool row.
- It adds the bet to pool balance and subtracts any payout.
- It records both bet and payout transactions atomically within the same DB transaction.

## Risk findings
### 1. Limits are advisory, not enforcement
- `checkPayoutLimits()` only adjusts RNG parameters; it does not enforce a maximum payout during or after the spin.
- If the slot engine or future promotions produce a payout higher than `effectiveMaxMultiplier`, the pool may still pay out.
- Because the method returns `canPay=true` always, the system cannot abort unsafe spins based on pool risk.

### 2. Post-facto pool accounting
- `processSpin()` executes after the round is completed and after credit settlement.
- If the game outcome or credit settlement fails after the spin, the pool has already been exposed to the risk without a guaranteed rollback path.
- If pool processing fails, the spin result is still returned and no retry or reconciliation is triggered.

### 3. Negative balance is possible
- `processSpin()` permits the pool balance to go negative temporarily if payout exceeds the current balance after bet entry.
- There is no check or reject condition when `balanceAfter` is negative.
- This may mask hidden liability and create misleading pool health metrics.

### 4. Potential inconsistent phase/risk state
- `checkPayoutLimits()` calls `updatePhaseIfNeeded(pool)` and may save a new phase inside `checkPayoutLimits()`.
- The later `processSpin()` call uses the pool row again, but the code does not re-read the phase state after any external change.
- If the pool state changes between the check and commit, the spin may use stale phase/limit info.

### 5. Phase manipulation and admin control
- `AgentPool` supports manual phase override via `setPhase()` and `setAutoPhase()`.
- If admin or agent can access these endpoints, they can force a favorable phase and thereby alter payout behavior.
- Manual phase control is a risk if not strictly protected or audited.

### 6. Audit trail gaps on pool failure
- `poolService.processSpin()` logs failures but does not escalate or persist a failure state for later reconciliation.
- There is no dedicated mechanism to link failed `processSpin` attempts back to the original round or transaction.

### 7. Pool transaction semantics
- `recordBet()` and `recordPayout()` create separate transactions, but `processSpin()` creates both bet and payout entries in one atomic transaction.
- This is good for consistency, but only if `processSpin()` runs reliably.
- The main risk is that the pool ledger may lag the game outcome because updates occur only after spin completion.

### 8. No cross-check between pool and agent wallet totals
- Agent wallet debits/credits are separate from pool balance updates.
- There is no reconciliation between the operator's player balance and the pool's liquidity position.
- This separation allows pool liability to diverge from the actual money flow.

## Potential manipulation scenarios
### Low pool with high win chance
- If the pool is extremely low, the system still allows play.
- Win chance is reduced but not eliminated in some low-balance cases.
- A subtle bug or promotional override could still produce a large win even when the pool cannot support it.

### Concurrent spin race conditions
- `processSpin()` protects the pool row with a DB lock, but concurrent spins may still race against other balance-affecting operations like manual deposits or withdrawals.
- Because the lock is per pool row, concurrent game spins for the same agent are serialized, but manual pool adjustments can still introduce unexpected interim state.

### Unauthorized phase changes
- Manual phase override can artificially increase `normalWinChance` or `releaseMaxMultiplier` if unauthorized access exists.
- The code does not require a secondary approval step for phase changes.

## Recommendations
1. Enforce pool limits at runtime instead of only adjusting win probability:
   - Reject spins that would violate `maxRiskPercent` or `maxAbsolutePayout` if the pool is too weak.
   - Alternatively, add a hard cap on result payout before applying it.
2. Add a persistent reconciliation queue for failed `processSpin()` attempts.
3. Prevent negative pool balances or require a clear exception path when a spin would underflow.
4. Re-read pool state immediately prior to committing the spin to avoid stale phase decisions.
5. Audit manual phase changes and restrict access strictly to trusted admin roles.
6. Add reconciliation between agent wallet debits/credits and pool accounting.

## Summary
- The pool service has a strong audit trail model but treats risk controls as advisory.
- The biggest risk is that payout limits are not enforced, only used to modify RNG parameters.
- Post-facto accounting and no mandatory recovery for pool failures means liability can accumulate silently.
- This is a moderate to high risk in production if operator webhooks or slot engine behavior are compromised.

*Based on `src/services/pool.service.ts` and `src/database/entities/agent-pool.entity.ts`.*
