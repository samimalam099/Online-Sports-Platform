CREATE TABLE `policy_documents` (

  `id` VARCHAR(191) NOT NULL,
  `type` ENUM('TERMS_AND_CONDITIONS','PRIVACY_POLICY','REFUND_CANCELLATION','BOOKING_POLICY','GROUND_ACADEMY_POLICY','ORGANIZER_EVENT_POLICY','SPORTS_COACH_POLICY','PAYMENT_WALLET_POLICY','COMMUNITY_GUIDELINES','MARKETPLACE_POLICY','PLAYER_ACCOUNT_POLICY') NOT NULL,
  `title` VARCHAR(191) NOT NULL,
  `description` TEXT NULL,
  `isMandatory` BOOLEAN NOT NULL DEFAULT true,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` DATETIME(3) NOT NULL,
  UNIQUE INDEX `policy_documents_type_key` (`type`),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `policy_versions` (
  `id` VARCHAR(191) NOT NULL,
  `policyDocumentId` VARCHAR(191) NOT NULL,
  `version` VARCHAR(191) NOT NULL,
  `content` LONGTEXT NOT NULL,
  `contentHindi` LONGTEXT NULL,
  `summary` TEXT NULL,
  `isPublished` BOOLEAN NOT NULL DEFAULT false,
  `effectiveDate` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `changelog` TEXT NULL,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` DATETIME(3) NOT NULL,
  INDEX `policy_versions_policyDocumentId_idx` (`policyDocumentId`),
  INDEX `policy_versions_isPublished_idx` (`isPublished`),
  UNIQUE INDEX `policy_versions_policyDocumentId_version_key` (`policyDocumentId`, `version`),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `user_policy_acceptances` (
  `id` VARCHAR(191) NOT NULL,
  `userId` VARCHAR(191) NOT NULL,
  `policyVersionId` VARCHAR(191) NOT NULL,
  `ipAddress` VARCHAR(191) NULL,
  `userAgent` VARCHAR(191) NULL,
  `acceptedAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX `user_policy_acceptances_userId_idx` (`userId`),
  INDEX `user_policy_acceptances_policyVersionId_idx` (`policyVersionId`),
  UNIQUE INDEX `user_policy_acceptances_userId_policyVersionId_key` (`userId`, `policyVersionId`),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cancellation_requests` (
  `id` VARCHAR(191) NOT NULL,
  `bookingId` VARCHAR(191) NULL,
  `bookingType` VARCHAR(191) NOT NULL DEFAULT 'GROUND',
  `userId` VARCHAR(191) NOT NULL,
  `initiatorId` VARCHAR(191) NOT NULL,
  `initiatorRole` ENUM('PLAYER','ORGANIZER','COACH','GROUND_OWNER','ADMIN') NOT NULL DEFAULT 'PLAYER',
  `reason` TEXT NOT NULL,
  `policyVersionId` VARCHAR(191) NULL,
  `scheduledStartTime` DATETIME(3) NOT NULL,
  `cancelledAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `hoursBeforeStart` DOUBLE NOT NULL,
  `originalAmountPaise` INTEGER NOT NULL,
  `eligibleAmountPaise` INTEGER NOT NULL,
  `refundPercentage` DOUBLE NOT NULL,
  `refundAmountPaise` INTEGER NOT NULL,
  `retainedAmountPaise` INTEGER NOT NULL,
  `nonRefundableFeePaise` INTEGER NOT NULL DEFAULT 0,
  `applicableRule` VARCHAR(191) NOT NULL DEFAULT 'RULE_C_LESS_THAN_12_HOURS',
  `status` ENUM('PENDING_REVIEW','APPROVED','PROCESSED','REJECTED') NOT NULL DEFAULT 'PROCESSED',
  `reviewNotes` TEXT NULL,
  `reviewedByAdminId` VARCHAR(191) NULL,
  `reviewedAt` DATETIME(3) NULL,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` DATETIME(3) NOT NULL,
  INDEX `cancellation_requests_bookingId_idx` (`bookingId`),
  INDEX `cancellation_requests_userId_idx` (`userId`),
  INDEX `cancellation_requests_initiatorId_idx` (`initiatorId`),
  INDEX `cancellation_requests_status_idx` (`status`),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `refund_transactions` (
  `id` VARCHAR(191) NOT NULL,
  `cancellationRequestId` VARCHAR(191) NOT NULL,
  `userId` VARCHAR(191) NOT NULL,
  `amountPaise` INTEGER NOT NULL,
  `currency` VARCHAR(191) NOT NULL DEFAULT 'INR',
  `provider` VARCHAR(191) NOT NULL DEFAULT 'MANUAL_OR_WALLET',
  `providerReference` VARCHAR(191) NULL,
  `idempotencyKey` VARCHAR(191) NOT NULL,
  `status` ENUM('PENDING','PROCESSING','SUCCESS','FAILED','CANCELLED') NOT NULL DEFAULT 'PENDING',
  `failureReason` TEXT NULL,
  `processedAt` DATETIME(3) NULL,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` DATETIME(3) NOT NULL,
  UNIQUE INDEX `refund_transactions_idempotencyKey_key` (`idempotencyKey`),
  INDEX `refund_transactions_cancellationRequestId_idx` (`cancellationRequestId`),
  INDEX `refund_transactions_userId_idx` (`userId`),
  INDEX `refund_transactions_status_idx` (`status`),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `policy_audit_logs` (
  `id` VARCHAR(191) NOT NULL,
  `actorId` VARCHAR(191) NOT NULL,
  `action` VARCHAR(191) NOT NULL,
  `entityType` VARCHAR(191) NOT NULL,
  `entityId` VARCHAR(191) NOT NULL,
  `previousState` JSON NULL,
  `newState` JSON NULL,
  `reason` TEXT NULL,
  `ipAddress` VARCHAR(191) NULL,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  INDEX `policy_audit_logs_actorId_idx` (`actorId`),
  INDEX `policy_audit_logs_entityType_entityId_idx` (`entityType`, `entityId`),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
