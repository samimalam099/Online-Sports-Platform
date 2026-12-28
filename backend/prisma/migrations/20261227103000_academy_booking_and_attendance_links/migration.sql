-- Link generic bookings optionally to an academy and academy session
ALTER TABLE `bookings`
  ADD COLUMN `academyId` VARCHAR(191) NULL,
  ADD COLUMN `academySessionId` VARCHAR(191) NULL,
  ADD INDEX `bookings_academyId_bookingDate_status_idx` (`academyId`, `bookingDate`, `status`),
  ADD INDEX `bookings_academySessionId_idx` (`academySessionId`);

ALTER TABLE `bookings`
  ADD CONSTRAINT `bookings_academyId_fkey`
    FOREIGN KEY (`academyId`) REFERENCES `academies`(`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `bookings_academySessionId_fkey`
    FOREIGN KEY (`academySessionId`) REFERENCES `academy_sessions`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- Persist academy batch/session attendance in MySQL (replaces in-memory Map)
CREATE TABLE `academy_session_attendances` (
  `id` VARCHAR(191) NOT NULL,
  `academyId` VARCHAR(191) NOT NULL,
  `sessionId` VARCHAR(191) NOT NULL,
  `playerId` VARCHAR(191) NOT NULL,
  `attendanceDate` VARCHAR(191) NOT NULL,
  `status` ENUM('PRESENT', 'ABSENT', 'LATE') NOT NULL DEFAULT 'PRESENT',
  `remarks` VARCHAR(191) NULL,
  `markedBy` VARCHAR(191) NULL,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` DATETIME(3) NOT NULL,
  UNIQUE INDEX `academy_session_attendances_sessionId_playerId_attendanceDat_key` (`sessionId`, `playerId`, `attendanceDate`),
  INDEX `academy_session_attendances_academyId_attendanceDate_idx` (`academyId`, `attendanceDate`),
  INDEX `academy_session_attendances_sessionId_idx` (`sessionId`),
  INDEX `academy_session_attendances_playerId_idx` (`playerId`),
  PRIMARY KEY (`id`),
  CONSTRAINT `academy_session_attendances_academyId_fkey`
    FOREIGN KEY (`academyId`) REFERENCES `academies`(`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `academy_session_attendances_sessionId_fkey`
    FOREIGN KEY (`sessionId`) REFERENCES `academy_sessions`(`id`) ON DELETE CASCADE ON UPDATE CASCADE
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
