-- Non-destructive additive migration for persistent match scoring events and active player state
CREATE TABLE IF NOT EXISTS `match_scoring_events` (
  `id` VARCHAR(191) NOT NULL,
  `matchId` VARCHAR(191) NOT NULL,
  `gameType` VARCHAR(191) NOT NULL,
  `teamId` VARCHAR(191) NULL,
  `playerId` VARCHAR(191) NULL,
  `secondaryPlayerId` VARCHAR(191) NULL,
  `eventType` VARCHAR(191) NOT NULL,
  `eventValue` DOUBLE NOT NULL DEFAULT 0,
  `period` VARCHAR(191) NOT NULL DEFAULT 'INNINGS_1',
  `sequenceNumber` INTEGER NOT NULL,
  `metadata` JSON NULL,
  `clientEventId` VARCHAR(191) NULL,
  `isReversed` BOOLEAN NOT NULL DEFAULT false,
  `createdAt` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

  UNIQUE INDEX `match_scoring_events_matchId_sequenceNumber_key`(`matchId`, `sequenceNumber`),
  UNIQUE INDEX `match_scoring_events_matchId_clientEventId_key`(`matchId`, `clientEventId`),
  INDEX `match_scoring_events_matchId_createdAt_idx`(`matchId`, `createdAt`),
  PRIMARY KEY (`id`),
  CONSTRAINT `match_scoring_events_matchId_fkey` FOREIGN KEY (`matchId`) REFERENCES `matches`(`id`) ON DELETE CASCADE ON UPDATE CASCADE
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `match_active_player_states` (
  `id` VARCHAR(191) NOT NULL,
  `matchId` VARCHAR(191) NOT NULL,
  `strikerId` VARCHAR(191) NULL,
  `nonStrikerId` VARCHAR(191) NULL,
  `bowlerId` VARCHAR(191) NULL,
  `innings` VARCHAR(191) NULL,
  `battingTeamId` VARCHAR(191) NULL,
  `bowlingTeamId` VARCHAR(191) NULL,
  `maxOvers` INTEGER NULL,
  `updatedAt` DATETIME(3) NOT NULL,

  UNIQUE INDEX `match_active_player_states_matchId_key`(`matchId`),
  PRIMARY KEY (`id`),
  CONSTRAINT `match_active_player_states_matchId_fkey` FOREIGN KEY (`matchId`) REFERENCES `matches`(`id`) ON DELETE CASCADE ON UPDATE CASCADE
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
