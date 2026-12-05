-- Non-destructive additive migration for Wallet PIN lockout, partner refund liability, and WalletTransaction idempotency
ALTER TABLE `wallets`
  ADD COLUMN `pinFailedAttempts` INT NOT NULL DEFAULT 0,
  ADD COLUMN `pinLockedUntil` DATETIME(3) NULL,
  ADD COLUMN `refundLiabilityPaise` INT NOT NULL DEFAULT 0;

ALTER TABLE `wallet_transactions`
  ADD COLUMN `idempotencyKey` VARCHAR(191) NULL;

CREATE UNIQUE INDEX `wallet_transactions_userId_idempotencyKey_key`
  ON `wallet_transactions`(`userId`, `idempotencyKey`);

ALTER TABLE `order_items`
  ADD COLUMN `sellerId` VARCHAR(191) NULL,
  ADD COLUMN `fulfillmentStatus` ENUM('PENDING','CONFIRMED','PROCESSING','PACKED','SHIPPED','OUT_FOR_DELIVERY','DELIVERED','CANCELLED','RETURN_REQUESTED','RETURNED','REFUNDED') NOT NULL DEFAULT 'PENDING',
  ADD COLUMN `courierName` VARCHAR(191) NULL,
  ADD COLUMN `trackingNumber` VARCHAR(191) NULL;

CREATE INDEX `order_items_sellerId_idx` ON `order_items`(`sellerId`);
