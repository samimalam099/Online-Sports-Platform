ALTER TABLE `bookings`
    ADD COLUMN `resourceId` VARCHAR(191) NULL,
    ADD COLUMN `paymentId` VARCHAR(191) NULL,
    ADD COLUMN `reservationId` VARCHAR(191) NULL,
    ADD COLUMN `groundBaseAmountPaise` INTEGER NULL;

CREATE UNIQUE INDEX `bookings_paymentId_key` ON `bookings`(`paymentId`);
CREATE INDEX `bookings_groundId_resourceId_bookingDate_startTime_idx`
    ON `bookings`(`groundId`, `resourceId`, `bookingDate`, `startTime`);
CREATE INDEX `bookings_reservationId_idx` ON `bookings`(`reservationId`);

CREATE TABLE `ground_booking_reservations` (
    `id` VARCHAR(191) NOT NULL,
    `userId` VARCHAR(191) NOT NULL,
    `groundId` VARCHAR(191) NOT NULL,
    `resourceId` VARCHAR(191) NOT NULL,
    `slots` JSON NOT NULL,
    `totalAmountPaise` INTEGER NOT NULL,
    `status` VARCHAR(191) NOT NULL DEFAULT 'HELD',
    `expiresAt` DATETIME(3) NOT NULL,
    `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updatedAt` DATETIME(3) NOT NULL,

    INDEX `ground_booking_reservations_groundId_resourceId_status_expiresAt_idx`(`groundId`, `resourceId`, `status`, `expiresAt`),
    INDEX `ground_booking_reservations_userId_status_idx`(`userId`, `status`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

ALTER TABLE `ground_booking_reservations`
    ADD CONSTRAINT `ground_booking_reservations_userId_fkey`
        FOREIGN KEY (`userId`) REFERENCES `users`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    ADD CONSTRAINT `ground_booking_reservations_groundId_fkey`
        FOREIGN KEY (`groundId`) REFERENCES `grounds`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE `bookings`
    ADD CONSTRAINT `bookings_reservationId_fkey`
        FOREIGN KEY (`reservationId`) REFERENCES `ground_booking_reservations`(`id`)
        ON DELETE SET NULL ON UPDATE CASCADE;

CREATE UNIQUE INDEX `cancellation_requests_bookingId_key`
    ON `cancellation_requests`(`bookingId`);

ALTER TABLE `cancellation_requests`
    ADD COLUMN `coachBookingId` VARCHAR(191) NULL;

CREATE UNIQUE INDEX `cancellation_requests_coachBookingId_key`
    ON `cancellation_requests`(`coachBookingId`);

ALTER TABLE `cancellation_requests`
    ADD CONSTRAINT `cancellation_requests_coachBookingId_fkey`
        FOREIGN KEY (`coachBookingId`) REFERENCES `coach_bookings`(`id`)
        ON DELETE SET NULL ON UPDATE CASCADE;
