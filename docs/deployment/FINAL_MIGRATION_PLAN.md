# Final Database Migration Plan

**Migrations:**
1. `backend/prisma/migrations/20261205000000_wallet_pin_lockout_and_idempotency/migration.sql`
2. `backend/prisma/migrations/20261205010000_scoring_persistence_tables/migration.sql`
3. `backend/prisma/migrations/20261205020000_marketplace_gateway_order_ids/migration.sql`

**Target Engine:** MySQL 8.0+ (Prisma ORM v5.22.0)  
**Verified Against:** Isolated local MySQL 8.0 database `playxera_test` and seeded disposable copy `playxera_mig_test`.

---

## 1. Expected Additive Schema Changes

1. `wallets`:
   - `pinFailedAttempts INT NOT NULL DEFAULT 0`
   - `pinLockedUntil DATETIME(3) NULL`
   - `refundLiabilityPaise INT NOT NULL DEFAULT 0`
2. `wallet_transactions`:
   - `idempotencyKey VARCHAR(191) NULL`
   - `UNIQUE INDEX wallet_transactions_userId_idempotencyKey_key (userId, idempotencyKey)`
3. `order_items`:
   - `sellerId VARCHAR(191) NULL` + `INDEX order_items_sellerId_idx (sellerId)`
   - `fulfillmentStatus ENUM(...) NOT NULL DEFAULT 'PENDING'`
   - `courierName VARCHAR(191) NULL`
   - `trackingNumber VARCHAR(191) NULL`
4. `match_scoring_events` & `match_active_player_states`:
   - `CREATE TABLE IF NOT EXISTS` for persistent live scorecard events & active striker/non-striker/bowler state.
5. `orders`:
   - `gatewayOrderId VARCHAR(191) NULL` + `INDEX orders_gatewayOrderId_idx (gatewayOrderId)`
   - `gatewayPaymentId VARCHAR(191) NULL` + `INDEX orders_gatewayPaymentId_idx (gatewayPaymentId)`
   - `gatewayRefundId VARCHAR(191) NULL`

*(All changes are 100% additive and non-destructive; existing production users, wallets, bookings, and orders keep valid defaults.)*

---

## 2. Pre-Migration Checks & Backup

```bash
# 1. Verify no duplicate non-null idempotency keys exist (should return 0 rows)
mysql -u <user> -p <database> -e "SELECT userId, COUNT(*) FROM wallet_transactions WHERE idempotencyKey IS NOT NULL GROUP BY userId, idempotencyKey HAVING COUNT(*) > 1;"

# 2. Take a consistent pre-migration backup
mysqldump --single-transaction --routines --triggers -u <user> -p <database> > backup_pre_stabilization_$(date +%F_%H%M%S).sql
```

---

## 3. Execution Commands

```bash
cd backend
npx prisma validate
npx prisma migrate status

# Option A: If production already tracks _prisma_migrations cleanly:
npx prisma migrate deploy

# Option B: If earlier migrations (20260902000000_init .. 20261204203000_harden_ground_booking_payment)
# were applied via `db push` and not recorded in _prisma_migrations, baseline them first (never reset!):
# npx prisma migrate resolve --applied 20260902000000_init
# npx prisma migrate resolve --applied 20260914103701_init
# npx prisma migrate resolve --applied 20261115220900_add_user_follows
# npx prisma migrate resolve --applied 20261204203000_harden_ground_booking_payment
# Then run:
# npx prisma migrate deploy

npx prisma generate
npm run build
```

---

## 4. Post-Migration Verification

```sql
SHOW COLUMNS FROM wallets WHERE Field IN ('pinFailedAttempts', 'pinLockedUntil', 'refundLiabilityPaise');
SHOW COLUMNS FROM wallet_transactions WHERE Field = 'idempotencyKey';
SHOW INDEX FROM wallet_transactions WHERE Key_name = 'wallet_transactions_userId_idempotencyKey_key';
SHOW COLUMNS FROM order_items WHERE Field IN ('sellerId', 'fulfillmentStatus', 'courierName', 'trackingNumber');
SHOW COLUMNS FROM orders WHERE Field IN ('gatewayOrderId', 'gatewayPaymentId', 'gatewayRefundId');
SHOW TABLES LIKE 'match_scoring_events';
SHOW TABLES LIKE 'match_active_player_states';
```

---

## 5. Recovery & Rollback Limitations

- **Do NOT blindly restore `backup_pre_stabilization_*.sql` if post-migration financial transactions or bookings have already been accepted**, as restoring an old dump would erase newly captured payments and ledger entries.
- Instead, if an application rollback is required after live traffic has occurred, deploy the previous application build or forward-fix while preserving the additive columns (`wallets`, `wallet_transactions`, `order_items`), which are backward-compatible with older queries.
