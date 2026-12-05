-- Non-destructive additive migration for persistent marketplace Razorpay gateway identifiers
ALTER TABLE `orders`
  ADD COLUMN `gatewayOrderId` VARCHAR(191) NULL,
  ADD COLUMN `gatewayPaymentId` VARCHAR(191) NULL,
  ADD COLUMN `gatewayRefundId` VARCHAR(191) NULL;

CREATE INDEX `orders_gatewayOrderId_idx` ON `orders`(`gatewayOrderId`);
CREATE INDEX `orders_gatewayPaymentId_idx` ON `orders`(`gatewayPaymentId`);
