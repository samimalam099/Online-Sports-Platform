# Final Database Migration Plan

**Migration:** `backend/prisma/migrations/20261205000000_wallet_pin_lockout_and_idempotency/migration.sql`  
**Target Engine:** MySQL 8.0+ (Prisma ORM v5.22.0)  
**Verified Against:** Isolated local MySQL 8.0 database `playxera_test` (`prisma db push` + `mysql.integration.e2e-spec.ts` `4/4` passing).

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

*(All changes are 100% additive and non-destructive; existing rows keep valid defaults and `NULL` idempotency keys are permitted by MySQL unique indexes.)*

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
npx prisma migrate deploy   # or `npx prisma db push` if server lacks _prisma_migrations history (never use --accept-data-loss)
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
```

---

## 5. Recovery & Rollback Limitations

- **Do NOT blindly restore `backup_pre_stabilization_*.sql` if post-migration financial transactions or bookings have already been accepted**, as restoring an old dump would erase newly captured payments and ledger entries.
- Instead, if an application rollback is required after live traffic has occurred, deploy the previous application build or forward-fix while preserving the additive columns (`wallets`, `wallet_transactions`, `order_items`), which are backward-compatible with older queries.
