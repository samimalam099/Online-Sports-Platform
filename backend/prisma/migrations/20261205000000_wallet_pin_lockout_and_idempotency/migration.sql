-- Non-destructive additive migration for Wallet PIN lockout and WalletTransaction idempotency
ALTER TABLE `wallets`
  ADD COLUMN `pinFailedAttempts` INT NOT NULL DEFAULT 0,
  ADD COLUMN `pinLockedUntil` DATETIME(3) NULL;

ALTER TABLE `wallet_transactions`
  ADD COLUMN `idempotencyKey` VARCHAR(191) NULL;

CREATE UNIQUE INDEX `wallet_transactions_userId_idempotencyKey_key`
  ON `wallet_transactions`(`userId`, `idempotencyKey`);
