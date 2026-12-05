# PlayXera — Final Production Acceptance Report

**Branch:** `fix/final-production-stabilization`  
**Main Baseline Commit:** `ca6e394532a0ec7122a814b666fa305405079278`  
**Audited Code Commit:** `7135249033343ea410b3354ba6a17f69f13430f6`  
**Audit Date:** `2026-12-05`  
**Overall Verdict:** **`NO-GO` (Conditional Blockers Identified)**

---

## 1. Executive Summary

An independent production acceptance audit was conducted across all stabilization commits on `fix/final-production-stabilization` (`d16b24a8`, `a6c1ae5f`, `1d844c2c`, `2599623e`, `e57990a3`, `773da877`) and extended with real MySQL 8.0 concurrency, webhook, PIN, auth, scoring restart-persistence, and migration-safety verification (`71352490`).

While core ground booking reservations, wallet idempotency, partner refund liability tracking, atomic PIN lockout, session-bound JWT rotation, multi-seller fulfillment isolation, and live scoring MySQL persistence are verified against real MySQL (`playxera_test`), **three production-blocking gaps remain** (detailed in Section 3), requiring a **`NO-GO`** decision until resolved or explicitly scoped out.

---

## 2. Issues Discovered & Fixes Implemented During This Acceptance Audit

1. **Missing Prisma Migration for Scoring Tables (`match_scoring_events`, `match_active_player_states`)**
   - **Finding:** `backend/prisma/schema.prisma` defined `MatchScoringEvent` and `MatchActivePlayerState`, but `20261205000000_wallet_pin_lockout_and_idempotency/migration.sql` omitted them. Running `prisma migrate deploy` on production would fail to create these tables.
   - **Fix:** Added non-destructive additive migration [`20261205010000_scoring_persistence_tables/migration.sql`](file:///C:/Users/Asus/Desktop/Online-Sports-Platform/backend/prisma/migrations/20261205010000_scoring_persistence_tables/migration.sql) and verified both migrations on a seeded disposable MySQL database (`playxera_mig_test`).
2. **Scoring Active Player State & Team Order Restart Persistence (`scoring.service.ts`)**
   - **Finding:** [`ScoringService`](file:///C:/Users/Asus/Desktop/Online-Sports-Platform/backend/src/matches/scoring.service.ts) hydrated `matchEventsStore` from MySQL on cache miss, but did **not** hydrate `activePlayerStateStore` from `match_active_player_states`, silently swallowed non-`P2002` DB write errors on `matchScoringEvent.create`, and queried `matchTeams` without `orderBy` (risking Home/Away team swaps in MySQL).
   - **Fix:** Added `ensureActiveStateLoaded`, deterministic `orderBy: [{ createdAt: 'asc' }, { id: 'asc' }]` on `matchTeams`, `P2002` sequence/idempotency retry handling, and rethrowing unexpected DB persistence failures. Verified via fresh `ScoringService` restart test in [`mysql.integration.e2e-spec.ts`](file:///C:/Users/Asus/Desktop/Online-Sports-Platform/backend/test/mysql.integration.e2e-spec.ts).
3. **Marketplace Unpaid Order Auto-Confirmation, Refund Message & Webhook Reconciliation**
   - **Finding:** [`MarketplaceService.createOrder`](file:///C:/Users/Asus/Desktop/Online-Sports-Platform/backend/src/marketplace/marketplace.service.ts) set `orderStatus = CONFIRMED` even when `finalPayable > 0` (`paymentStatus = PENDING`) for non-COD methods; `cancelOrder` returned a misleading wallet-refund message when `gatewayPaid > 0`; and [`WalletService.processRazorpayWebhook`](file:///C:/Users/Asus/Desktop/Online-Sports-Platform/backend/src/wallet/wallet.service.ts) lacked `refund.processed` / `refund.failed` reconciliation.
   - **Fix:** Kept unpaid (`finalPayable > 0`) orders in `PENDING` status, corrected `cancelOrder` refund messaging to distinguish wallet vs. pending gateway refunds, and added `refund.processed` / `refund.failed` webhook handling in `WalletService.processRazorpayWebhook` (verified against `playxera_test`).
4. **Dead AI Video-Analysis UI Link**
   - **Finding:** [`player_performance_dashboard_page.dart`](file:///C:/Users/Asus/Desktop/Online-Sports-Platform/lib/features/player_performance/presentation/pages/player_performance_dashboard_page.dart) still displayed `"Recent AI Video Analyses"` and navigated to removed route `/player/video-analysis-detail`.
   - **Fix:** Updated heading to `"Recent Match Videos"` and removed the dead route navigation.

---

## 3. Remaining Production Blockers (`NO-GO` Drivers)

| ID | Severity | Area | Finding | Required Action Before `GO` |
| :--- | :---: | :--- | :--- | :--- |
| **BLK-01** | **CRITICAL** | Marketplace Gateway Refunds & Checkout | `MarketplaceService.createOrder` does not create/verify a Razorpay payment order or store a Razorpay `payment_id` on `Order.paymentId`, `cancelOrder` does not call Razorpay's refund API (`POST /v1/payments/{id}/refund`), and `updateSellerOrderStatus` does not credit seller wallets upon `DELIVERED` settlement. | Implement Razorpay marketplace payment verification, automated refund API initiation, and seller earnings settlement — or disable non-Wallet/non-COD marketplace checkout in production. |
| **BLK-02** | **HIGH** | Target Database Schema Sync | Observed live `P2022` error on `playxera_db.wallets.pinFailedAttempts` when running the updated backend against an un-migrated database. | Apply `20261205000000_wallet_pin_lockout_and_idempotency` and `20261205010000_scoring_persistence_tables` to target DB before starting the updated backend. |
| **BLK-03** | **MEDIUM** | Financial Column Types | Monetary columns (`wallets.balance`, `orders.totalAmount`, `wallet_transactions.amount`) remain `DOUBLE`/`Float` alongside `amountPaise` / `refundLiabilityPaise` (`INT`). Integer paise arithmetic is enforced in liability/transaction recording, but schema-wide `DECIMAL(12,2)` or paise-only migration is deferred. | Schedule non-destructive `DECIMAL(12,2)` / paise column standardization if sub-rupee fractional rounding drift is observed. |
| **BLK-04** | **MEDIUM** | Flutter Test Suite Debt | Full `flutter test --no-pub` reports `208 passed, 91 failed` (pre-existing stale mock expectations & network-dependent tests in `test/features/*` after repositories switched to real APIs). | Refactor obsolete mock tests in `test/features/*` to inject `Dio`/repository stubs. |

---

## 4. Verification Results (Observed Against Code Commit `71352490`)

| Check | Command | Result | Scope / Notes |
| :--- | :--- | :---: | :--- |
| **Prisma Schema** | `cd backend; npx prisma validate` | **PASS** | Validated `prisma/schema.prisma`. |
| **Backend Build** | `cd backend; npx nest build` | **PASS** | `npm run build` (`prisma generate`) hit Windows `EPERM` on `query_engine-windows.dll.node` due to running local dev server PID `36024`; `npx nest build` succeeded with exit code `0`. |
| **Backend Unit Suite** | `cd backend; npm test -- --runInBand` | **PASS** | `28/28` suites, `141/141` tests passed. |
| **Real MySQL Integration Suite** | `cd backend; npx jest --testRegex "mysql\.integration\.e2e-spec\.ts$" --runInBand` | **PASS** | `1/1` suite, `9/9` tests passed on isolated MySQL `playxera_test` (concurrency, idempotency, ledger sum reconciliation, webhooks, PIN lockout/legacy upgrade, auth rotation, multi-seller isolation, scoring restart persistence). |
| **Migration Safety (DB Copy)** | Seeded `playxera_mig_test` + `20261205000000` + `20261205010000` | **PASS** | Existing rows preserved (`wallets`, `wallet_transactions`, `order_items`, `matches`), `6` tables verified, disposable DB dropped. |
| **AI Removal Audit** | `git grep -ni "video-analysis\|openai\|anthropic\|gemini..." backend/src/ lib/` | **PASS** | `0` active AI routes/imports/SDKs in `backend/src/` or `lib/` (only a comment in `deep_link_service_impl.dart`). |
| **Flutter Static Analysis** | `flutter analyze --no-pub` | **0 errors** | `0` compile errors; `1,708` `info`/`warning` lints. |
| **Flutter Test Suite** | `flutter test --no-pub --reporter compact` | **208 / 299** | `208 passed, 91 failed` (obsolete mock/network tests; deterministic router/config/widget subset passed `7/7` prior to final report commit). |
| **Android Release APK** | `flutter build apk --release --no-pub` | **PASS** | Built `build/app/outputs/flutter-apk/app-release.apk` (`86.3MB`, `144.0s`). |

---

## 5. Migration & Rollback Plan

1. **Pre-Deploy Backup:** Take a full `mysqldump --single-transaction` backup before applying migrations.
2. **Apply Additive Migrations:**
   - `backend/prisma/migrations/20261205000000_wallet_pin_lockout_and_idempotency/migration.sql`
   - `backend/prisma/migrations/20261205010000_scoring_persistence_tables/migration.sql`
   - Run `npx prisma migrate deploy` (or `npx prisma db execute --file ...` if the target DB was initialized via `db push`).
3. **Rollback:** Both migrations are purely additive (`ADD COLUMN`, `CREATE INDEX`, `CREATE TABLE IF NOT EXISTS`). Application code rollback requires no destructive schema drop; if rollback of schema is ever needed, drop only the new columns/tables after confirming zero dependent writes.
