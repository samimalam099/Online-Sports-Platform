-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: playxera_db
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `playxera_db`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `playxera_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `playxera_db`;

--
-- Table structure for table `academies`
--

DROP TABLE IF EXISTS `academies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `academies` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ownerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `academyName` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `phone` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `postalCode` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `latitude` double DEFAULT NULL,
  `longitude` double DEFAULT NULL,
  `logoUrl` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `images` json DEFAULT NULL,
  `facilities` json DEFAULT NULL,
  `openingTime` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `closingTime` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verificationStatus` enum('PENDING','VERIFIED','REJECTED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `requiresApproval` tinyint(1) NOT NULL DEFAULT '1',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `academies_slug_key` (`slug`),
  KEY `academies_city_idx` (`city`),
  KEY `academies_state_idx` (`state`),
  KEY `academies_verificationStatus_idx` (`verificationStatus`),
  KEY `academies_isActive_idx` (`isActive`),
  KEY `academies_ownerId_idx` (`ownerId`),
  CONSTRAINT `academies_ownerId_fkey` FOREIGN KEY (`ownerId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `academies`
--

LOCK TABLES `academies` WRITE;
/*!40000 ALTER TABLE `academies` DISABLE KEYS */;
INSERT INTO `academies` VALUES ('02024762-1fee-4422-9075-0522716962f9','143d7cb7-697b-4907-8ea4-26d5555af4f3','Bangalore Champions Academy 049880','bangalore-champions-academy-049880-1789379050603','Elite multisport training academy',NULL,NULL,'Koramangala, Bangalore','Bangalore','Karnataka','India',NULL,NULL,NULL,NULL,NULL,'[\"Indoor Nets\", \"Gym\", \"Video Room\"]','06:00','21:00','PENDING',1,1,'2026-09-14 09:44:10.608','2026-09-14 09:44:10.608'),('401c82dc-98f6-494b-9721-c14f6419cb18','26bb02d1-9287-4323-b73d-ee98f57cd9ad','Playxera Champion Academy','playxera-champion-academy','Premier sports academy offering professional coaching in Cricket & Football.','9876543210','academy@playxera.com','Bandra Sports Complex, Mumbai','Mumbai','Maharashtra','India',NULL,NULL,NULL,NULL,NULL,NULL,'06:00 AM','09:00 PM','VERIFIED',0,1,'2026-09-13 17:34:22.045','2026-09-13 17:34:22.045'),('72ca76bc-b1e5-4466-9a66-b504f6783208','08829402-4dde-42d8-b4b2-a715f47d9ab9','Bangalore Champions Academy 071865','bangalore-champions-academy-071865-1789379072534','Elite multisport training academy',NULL,NULL,'Koramangala, Bangalore','Bangalore','Karnataka','India',NULL,NULL,NULL,NULL,NULL,'[\"Indoor Nets\", \"Gym\", \"Video Room\"]','06:00','21:00','VERIFIED',1,1,'2026-09-14 09:44:32.537','2026-09-14 09:44:32.645');
/*!40000 ALTER TABLE `academies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `academy_coaches`
--

DROP TABLE IF EXISTS `academy_coaches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `academy_coaches` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `academyId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `coachId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'HEAD_COACH',
  `status` enum('PENDING','ACTIVE','INACTIVE','REMOVED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `joinedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `academy_coaches_academyId_coachId_key` (`academyId`,`coachId`),
  KEY `academy_coaches_academyId_idx` (`academyId`),
  KEY `academy_coaches_coachId_idx` (`coachId`),
  CONSTRAINT `academy_coaches_academyId_fkey` FOREIGN KEY (`academyId`) REFERENCES `academies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `academy_coaches_coachId_fkey` FOREIGN KEY (`coachId`) REFERENCES `coach_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `academy_coaches`
--

LOCK TABLES `academy_coaches` WRITE;
/*!40000 ALTER TABLE `academy_coaches` DISABLE KEYS */;
INSERT INTO `academy_coaches` VALUES ('4b50853b-4d25-4e78-b762-a2354ad703ba','02024762-1fee-4422-9075-0522716962f9','f1999ba4-20e7-41fb-9e51-0afed4a33c89','HEAD_COACH','ACTIVE','2026-09-14 09:44:10.672','2026-09-14 09:44:10.672','2026-09-14 09:44:10.672'),('fcbca5a1-9eac-421c-99da-ffc1854325f5','72ca76bc-b1e5-4466-9a66-b504f6783208','c76de8ac-f477-4118-a470-27582d6fd0bb','HEAD_COACH','ACTIVE','2026-09-14 09:44:32.588','2026-09-14 09:44:32.588','2026-09-14 09:44:32.588');
/*!40000 ALTER TABLE `academy_coaches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `academy_memberships`
--

DROP TABLE IF EXISTS `academy_memberships`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `academy_memberships` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `academyId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `playerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('PENDING','ACTIVE','REJECTED','CANCELLED','EXPIRED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `startDate` datetime(3) DEFAULT NULL,
  `endDate` datetime(3) DEFAULT NULL,
  `fee` double NOT NULL DEFAULT '0',
  `planName` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `joinedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `academy_memberships_academyId_idx` (`academyId`),
  KEY `academy_memberships_playerId_idx` (`playerId`),
  KEY `academy_memberships_status_idx` (`status`),
  KEY `academy_memberships_sportId_idx` (`sportId`),
  CONSTRAINT `academy_memberships_academyId_fkey` FOREIGN KEY (`academyId`) REFERENCES `academies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `academy_memberships_playerId_fkey` FOREIGN KEY (`playerId`) REFERENCES `player_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `academy_memberships_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `academy_memberships`
--

LOCK TABLES `academy_memberships` WRITE;
/*!40000 ALTER TABLE `academy_memberships` DISABLE KEYS */;
INSERT INTO `academy_memberships` VALUES ('01f1a060-74d8-42c0-a7ab-ea87b6179808','72ca76bc-b1e5-4466-9a66-b504f6783208','328fcf14-5c7f-41ba-9f48-e6bd8f3df495','f348d568-6289-4a61-99cd-9a6c3296415f','CANCELLED',NULL,NULL,2500,'Monthly Elite Plan','2026-09-14 09:44:32.665','2026-09-14 09:44:32.665','2026-09-14 09:44:32.698');
/*!40000 ALTER TABLE `academy_memberships` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `academy_sessions`
--

DROP TABLE IF EXISTS `academy_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `academy_sessions` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `academyId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `coachId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `dayOfWeek` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `startTime` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `endTime` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `durationMinutes` int NOT NULL DEFAULT '60',
  `capacity` int NOT NULL DEFAULT '20',
  `price` double NOT NULL DEFAULT '0',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `academy_sessions_academyId_idx` (`academyId`),
  KEY `academy_sessions_sportId_idx` (`sportId`),
  KEY `academy_sessions_coachId_idx` (`coachId`),
  CONSTRAINT `academy_sessions_academyId_fkey` FOREIGN KEY (`academyId`) REFERENCES `academies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `academy_sessions_coachId_fkey` FOREIGN KEY (`coachId`) REFERENCES `coach_profiles` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `academy_sessions_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `academy_sessions`
--

LOCK TABLES `academy_sessions` WRITE;
/*!40000 ALTER TABLE `academy_sessions` DISABLE KEYS */;
INSERT INTO `academy_sessions` VALUES ('05e7f910-6a9f-4f70-b52f-bb8be0f4b392','02024762-1fee-4422-9075-0522716962f9','f348d568-6289-4a61-99cd-9a6c3296415f','f1999ba4-20e7-41fb-9e51-0afed4a33c89','Morning Elite Batch','Advanced batting and bowling drills','MONDAY','07:00','08:30',60,15,2500,1,'2026-09-14 09:44:10.692','2026-09-14 09:44:10.692'),('425eca87-8443-45e8-bc9c-5bee85dc9e7b','72ca76bc-b1e5-4466-9a66-b504f6783208','f348d568-6289-4a61-99cd-9a6c3296415f','c76de8ac-f477-4118-a470-27582d6fd0bb','Morning Elite Batch','Advanced batting and bowling drills','MONDAY','07:00','08:30',60,15,2500,1,'2026-09-14 09:44:32.604','2026-09-14 09:44:32.604');
/*!40000 ALTER TABLE `academy_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `academy_sports`
--

DROP TABLE IF EXISTS `academy_sports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `academy_sports` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `academyId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `academy_sports_academyId_sportId_key` (`academyId`,`sportId`),
  KEY `academy_sports_academyId_idx` (`academyId`),
  KEY `academy_sports_sportId_idx` (`sportId`),
  CONSTRAINT `academy_sports_academyId_fkey` FOREIGN KEY (`academyId`) REFERENCES `academies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `academy_sports_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `academy_sports`
--

LOCK TABLES `academy_sports` WRITE;
/*!40000 ALTER TABLE `academy_sports` DISABLE KEYS */;
INSERT INTO `academy_sports` VALUES ('05a4459b-9f8d-4449-b35d-db9caaf7a794','02024762-1fee-4422-9075-0522716962f9','f348d568-6289-4a61-99cd-9a6c3296415f','2026-09-14 09:44:10.652'),('da6fd77c-f0bd-40a1-bb2a-3514901074ac','72ca76bc-b1e5-4466-9a66-b504f6783208','f348d568-6289-4a61-99cd-9a6c3296415f','2026-09-14 09:44:32.560');
/*!40000 ALTER TABLE `academy_sports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `achievements`
--

DROP TABLE IF EXISTS `achievements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `achievements` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `criteriaType` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `criteriaValue` int NOT NULL DEFAULT '1',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `achievements_sportId_idx` (`sportId`),
  KEY `achievements_criteriaType_idx` (`criteriaType`),
  KEY `achievements_isActive_idx` (`isActive`),
  CONSTRAINT `achievements_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `achievements`
--

LOCK TABLES `achievements` WRITE;
/*!40000 ALTER TABLE `achievements` DISABLE KEYS */;
INSERT INTO `achievements` VALUES ('06e48602-8342-473a-a5c2-5e4063169e41','4cd2fde8-d4cb-456b-86b2-2219ac55ae4e','First Century','Score 100 runs in a single official match',NULL,'MATCHES_PLAYED',1,1,'2026-09-14 09:30:08.086','2026-09-14 09:30:08.086');
/*!40000 ALTER TABLE `achievements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `adminId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `action` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `resourceType` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `resourceId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `metadata` json DEFAULT NULL,
  `status` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SUCCESS',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `audit_logs_adminId_idx` (`adminId`),
  KEY `audit_logs_resourceType_idx` (`resourceType`),
  KEY `audit_logs_createdAt_idx` (`createdAt`),
  CONSTRAINT `audit_logs_adminId_fkey` FOREIGN KEY (`adminId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bookings`
--

DROP TABLE IF EXISTS `bookings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bookings` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `bookingType` enum('GROUND','ACADEMY_SESSION','MEMBERSHIP') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'GROUND',
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `venueName` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bookingDate` datetime(3) NOT NULL,
  `startTime` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `endTime` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` double NOT NULL DEFAULT '0',
  `status` enum('PENDING','CONFIRMED','CANCELLED','COMPLETED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CONFIRMED',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `bookings_userId_idx` (`userId`),
  KEY `bookings_bookingType_idx` (`bookingType`),
  KEY `bookings_status_idx` (`status`),
  CONSTRAINT `bookings_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bookings`
--

LOCK TABLES `bookings` WRITE;
/*!40000 ALTER TABLE `bookings` DISABLE KEYS */;
INSERT INTO `bookings` VALUES ('dbe2583b-1cfc-4d67-9967-a99965bf1c94','7d6a4ead-b5c4-467a-9510-66a4cf837052','GROUND','Wankhede Arena 751597 Booking','Wankhede Arena 751597','Mumbai','2026-10-19 18:30:00.000','09:00','10:00',1000,'CANCELLED','2026-09-14 09:39:12.372','2026-09-14 09:39:12.415'),('ef6d0ffa-689c-47b2-9efb-6dd8c1805d47','27c468df-5c5a-4bb6-95a1-0bcab8c68802','GROUND','Delhi Turf Ground 413865 Booking','Delhi Turf Ground 413865','Delhi','2026-09-13 18:30:00.000','10:00','11:00',800,'CONFIRMED','2026-09-14 09:50:14.546','2026-09-14 09:50:14.546');
/*!40000 ALTER TABLE `bookings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `coach_availability`
--

DROP TABLE IF EXISTS `coach_availability`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coach_availability` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `coachId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dayOfWeek` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `startTime` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `endTime` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isAvailable` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `coach_availability_coachId_idx` (`coachId`),
  CONSTRAINT `coach_availability_coachId_fkey` FOREIGN KEY (`coachId`) REFERENCES `coach_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coach_availability`
--

LOCK TABLES `coach_availability` WRITE;
/*!40000 ALTER TABLE `coach_availability` DISABLE KEYS */;
/*!40000 ALTER TABLE `coach_availability` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `coach_profiles`
--

DROP TABLE IF EXISTS `coach_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coach_profiles` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `specialization` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `experienceYears` int NOT NULL DEFAULT '0',
  `qualification` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bio` text COLLATE utf8mb4_unicode_ci,
  `profileImage` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `profileImageUrl` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `certifications` json DEFAULT NULL,
  `achievements` json DEFAULT NULL,
  `ratingAverage` double NOT NULL DEFAULT '0',
  `totalReviews` int NOT NULL DEFAULT '0',
  `isAvailable` tinyint(1) NOT NULL DEFAULT '1',
  `verificationStatus` enum('PENDING','VERIFIED','REJECTED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `coach_profiles_userId_key` (`userId`),
  KEY `coach_profiles_city_idx` (`city`),
  KEY `coach_profiles_experienceYears_idx` (`experienceYears`),
  KEY `coach_profiles_verificationStatus_idx` (`verificationStatus`),
  CONSTRAINT `coach_profiles_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `coach_profiles`
--

LOCK TABLES `coach_profiles` WRITE;
/*!40000 ALTER TABLE `coach_profiles` DISABLE KEYS */;
INSERT INTO `coach_profiles` VALUES ('8483722e-0b30-4470-a46f-40e99504303a','5b3a2a0b-a044-4c7f-a677-91f5db5b40f4','Cricket Specialist',0,NULL,'Bangalore','Karnataka',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,1,'PENDING','2026-09-14 09:43:28.365','2026-09-14 09:43:28.365'),('c76de8ac-f477-4118-a470-27582d6fd0bb','a7a77b6e-3503-483e-a7a3-ad4bca320d84','Cricket Specialist',0,NULL,'Bangalore','Karnataka',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,1,'PENDING','2026-09-14 09:44:32.142','2026-09-14 09:44:32.142'),('f1999ba4-20e7-41fb-9e51-0afed4a33c89','fdd798be-44e2-4f08-83be-08cf3e5eb469','Cricket Specialist',0,NULL,'Bangalore','Karnataka',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,0,1,'PENDING','2026-09-14 09:44:10.200','2026-09-14 09:44:10.200');
/*!40000 ALTER TABLE `coach_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `device_tokens`
--

DROP TABLE IF EXISTS `device_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `device_tokens` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `platform` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ANDROID',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `device_tokens_token_key` (`token`),
  KEY `device_tokens_userId_idx` (`userId`),
  CONSTRAINT `device_tokens_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `device_tokens`
--

LOCK TABLES `device_tokens` WRITE;
/*!40000 ALTER TABLE `device_tokens` DISABLE KEYS */;
INSERT INTO `device_tokens` VALUES ('18698742-5ddd-4e8b-8cba-3a1cb626893c','27c468df-5c5a-4bb6-95a1-0bcab8c68802','fcm_token_test_413865','ANDROID','2026-09-14 09:50:14.809','2026-09-14 09:50:14.809');
/*!40000 ALTER TABLE `device_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `game_rules`
--

DROP TABLE IF EXISTS `game_rules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_rules` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `ruleType` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'GENERAL',
  `displayOrder` int NOT NULL DEFAULT '0',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `game_rules_sportId_idx` (`sportId`),
  KEY `game_rules_isActive_idx` (`isActive`),
  CONSTRAINT `game_rules_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `game_rules`
--

LOCK TABLES `game_rules` WRITE;
/*!40000 ALTER TABLE `game_rules` DISABLE KEYS */;
INSERT INTO `game_rules` VALUES ('a43fa208-2d9a-41c3-8fb7-12f9471a99a5','4cd2fde8-d4cb-456b-86b2-2219ac55ae4e','Standard Match Duration','A T20 cricket match consists of 20 overs per innings.','MATCH_LENGTH',0,1,'2026-09-14 09:30:18.365','2026-09-14 09:30:18.365');
/*!40000 ALTER TABLE `game_rules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `grounds`
--

DROP TABLE IF EXISTS `grounds`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `grounds` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT 'India',
  `address` text COLLATE utf8mb4_unicode_ci,
  `groundType` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'OUTDOOR',
  `pricePerHour` double NOT NULL DEFAULT '0',
  `description` text COLLATE utf8mb4_unicode_ci,
  `facilities` json DEFAULT NULL,
  `images` json DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `grounds_slug_key` (`slug`),
  KEY `grounds_city_idx` (`city`),
  KEY `grounds_state_idx` (`state`),
  KEY `grounds_groundType_idx` (`groundType`),
  KEY `grounds_isActive_idx` (`isActive`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `grounds`
--

LOCK TABLES `grounds` WRITE;
/*!40000 ALTER TABLE `grounds` DISABLE KEYS */;
INSERT INTO `grounds` VALUES ('12f059fc-dd9d-47c3-baad-f0823c3311f9','Wankhede Arena 751597','wankhede-arena-751597-1789378752322','Mumbai','Maharashtra','India','Marine Drive, Mumbai','OUTDOOR',1000,'World-class turf ground','[\"Floodlights\", \"Parking\", \"Changing Room\", \"Cafeteria\"]','[]',1,'2026-09-14 09:39:12.329','2026-09-14 09:39:12.329'),('519e4038-7f36-4d46-8853-2ca0c67b9aa1','Metro Badminton Hub','metro-badminton-hub','Mumbai','Maharashtra','India','Bandra West, Mumbai, Maharashtra 400050','INDOOR',600,'Air-conditioned wooden indoor badminton courts with BWF approved flooring.','[\"AC\", \"Locker Rooms\", \"Pro Shop\", \"Cafe\"]',NULL,1,'2026-09-13 17:34:22.035','2026-09-13 17:34:22.035'),('81b91a59-f335-41b7-9dcd-89b6ad9505fe','Bengaluru Sports Complex','bengaluru-sports-complex','Bengaluru','Karnataka','India','Koramangala 4th Block, Bengaluru, Karnataka 560034','OUTDOOR',1500,'Multi-sport turf arena with cricket pitch nets and football turf.','[\"Floodlights\", \"Shower\", \"Equipment Rental\"]',NULL,1,'2026-09-13 17:34:22.039','2026-09-13 17:34:22.039'),('8699640d-9028-45e2-9590-6d415dbd358d','Apex Sports Turf','apex-sports-turf','Mumbai','Maharashtra','India','Andheri East, Mumbai, Maharashtra 400069','OUTDOOR',1200,'Premium FIFA-standard synthetic turf ground for football and Box Cricket.','[\"Floodlights\", \"Changing Rooms\", \"Drinking Water\", \"Parking\"]',NULL,1,'2026-09-13 17:34:22.024','2026-09-13 17:34:22.024'),('9199ebd4-d693-470c-a4cf-2a70dbc25227','Delhi Turf Ground 413865','delhi-turf-ground-413865-1789379414525','Delhi','Maharashtra','India','','OUTDOOR',800,'','[\"Lighting\", \"Parking\", \"Changing Room\"]','[]',1,'2026-09-14 09:50:14.526','2026-09-14 09:50:14.526');
/*!40000 ALTER TABLE `grounds` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `match_players`
--

DROP TABLE IF EXISTS `match_players`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `match_players` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `matchId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `teamId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `playerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('PLAYER','CAPTAIN','VICE_CAPTAIN') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PLAYER',
  `selectionStatus` enum('SELECTED','SUBSTITUTE','REMOVED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SELECTED',
  `selectedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `match_players_matchId_teamId_playerId_key` (`matchId`,`teamId`,`playerId`),
  KEY `match_players_matchId_idx` (`matchId`),
  KEY `match_players_teamId_idx` (`teamId`),
  KEY `match_players_playerId_idx` (`playerId`),
  CONSTRAINT `match_players_matchId_fkey` FOREIGN KEY (`matchId`) REFERENCES `matches` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `match_players_playerId_fkey` FOREIGN KEY (`playerId`) REFERENCES `player_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `match_players_teamId_fkey` FOREIGN KEY (`teamId`) REFERENCES `teams` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `match_players`
--

LOCK TABLES `match_players` WRITE;
/*!40000 ALTER TABLE `match_players` DISABLE KEYS */;
INSERT INTO `match_players` VALUES ('7265773f-4eab-4b8d-aa72-57599490b0ff','8cd0afe7-f16e-47d3-9911-0512d10db72e','622b8a5d-dd18-474a-b2cc-4f90ef31e9e5','5356cc0f-dc26-4725-bbce-c442e8be8d62','VICE_CAPTAIN','SELECTED','2026-09-14 09:32:57.056'),('83f1df62-95b9-41be-a663-006b663f1db1','8cd0afe7-f16e-47d3-9911-0512d10db72e','622b8a5d-dd18-474a-b2cc-4f90ef31e9e5','e1fd4ce7-bb12-4ef2-bc72-1d79a5b7afc1','CAPTAIN','SELECTED','2026-09-14 09:32:57.007');
/*!40000 ALTER TABLE `match_players` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `match_registrations`
--

DROP TABLE IF EXISTS `match_registrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `match_registrations` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `matchId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `playerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('PENDING','APPROVED','REJECTED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `registeredAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `match_registrations_matchId_playerId_key` (`matchId`,`playerId`),
  KEY `match_registrations_matchId_idx` (`matchId`),
  KEY `match_registrations_playerId_idx` (`playerId`),
  KEY `match_registrations_status_idx` (`status`),
  CONSTRAINT `match_registrations_matchId_fkey` FOREIGN KEY (`matchId`) REFERENCES `matches` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `match_registrations_playerId_fkey` FOREIGN KEY (`playerId`) REFERENCES `player_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `match_registrations`
--

LOCK TABLES `match_registrations` WRITE;
/*!40000 ALTER TABLE `match_registrations` DISABLE KEYS */;
INSERT INTO `match_registrations` VALUES ('4c4b6f91-37f4-4de5-8c6c-26f52105f336','8cd0afe7-f16e-47d3-9911-0512d10db72e','5356cc0f-dc26-4725-bbce-c442e8be8d62','APPROVED','2026-09-14 09:32:56.858'),('64dfec7d-c9d4-404a-8fd9-b07328a337d0','eaaaf1d7-5c11-4594-bcdf-f2cf49cbcfc7','5c90da6f-a2f2-4fa5-a8ba-ed322fe2c20f','PENDING','2026-09-14 09:34:51.301'),('90d9f7c0-e132-461e-965f-6ad5cb19a61d','8cd0afe7-f16e-47d3-9911-0512d10db72e','e1fd4ce7-bb12-4ef2-bc72-1d79a5b7afc1','APPROVED','2026-09-14 09:32:56.799'),('bd6cb704-6ef6-4399-8c47-035304583ab3','6f107fe5-5a58-48a1-82e7-1e18722be410','dc0b64d9-79ff-4f5d-8dea-746571120ab0','PENDING','2026-09-14 09:32:35.846'),('f032de21-a69b-4a40-ab64-b52b76257bc8','6f107fe5-5a58-48a1-82e7-1e18722be410','60222776-d3ae-4256-94e1-5bb22abaf51e','PENDING','2026-09-14 09:32:35.886');
/*!40000 ALTER TABLE `match_registrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `match_teams`
--

DROP TABLE IF EXISTS `match_teams`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `match_teams` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `matchId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `teamId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('ASSIGNED','PLAYING','FINISHED','WITHDRAWN') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ASSIGNED',
  `score` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `result` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `match_teams_matchId_teamId_key` (`matchId`,`teamId`),
  KEY `match_teams_matchId_idx` (`matchId`),
  KEY `match_teams_teamId_idx` (`teamId`),
  CONSTRAINT `match_teams_matchId_fkey` FOREIGN KEY (`matchId`) REFERENCES `matches` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `match_teams_teamId_fkey` FOREIGN KEY (`teamId`) REFERENCES `teams` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `match_teams`
--

LOCK TABLES `match_teams` WRITE;
/*!40000 ALTER TABLE `match_teams` DISABLE KEYS */;
INSERT INTO `match_teams` VALUES ('0c8c066f-0fb7-43f8-a176-93c95025fcc0','8cd0afe7-f16e-47d3-9911-0512d10db72e','622b8a5d-dd18-474a-b2cc-4f90ef31e9e5','ASSIGNED',NULL,NULL,'2026-09-14 09:32:56.765'),('ae7c9328-9fe5-4ec0-9102-6509abd3bb1c','6f107fe5-5a58-48a1-82e7-1e18722be410','3392a26c-3c9f-4297-963a-8864b8e48f73','ASSIGNED',NULL,NULL,'2026-09-14 09:32:35.812');
/*!40000 ALTER TABLE `match_teams` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `matches`
--

DROP TABLE IF EXISTS `matches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `matches` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `organizerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `matchType` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'FRIENDLY',
  `venue` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `scheduledAt` datetime(3) NOT NULL,
  `registrationStart` datetime(3) DEFAULT NULL,
  `registrationEnd` datetime(3) DEFAULT NULL,
  `maxPlayers` int NOT NULL DEFAULT '22',
  `status` enum('DRAFT','REGISTRATION_OPEN','REGISTRATION_CLOSED','UPCOMING','LIVE','COMPLETED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DRAFT',
  `tournamentId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `roundNumber` int DEFAULT NULL,
  `matchNumber` int DEFAULT NULL,
  `tournamentGroupId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `matches_sportId_idx` (`sportId`),
  KEY `matches_organizerId_idx` (`organizerId`),
  KEY `matches_status_idx` (`status`),
  KEY `matches_scheduledAt_idx` (`scheduledAt`),
  KEY `matches_tournamentId_idx` (`tournamentId`),
  KEY `matches_tournamentGroupId_fkey` (`tournamentGroupId`),
  CONSTRAINT `matches_organizerId_fkey` FOREIGN KEY (`organizerId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `matches_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `matches_tournamentGroupId_fkey` FOREIGN KEY (`tournamentGroupId`) REFERENCES `tournament_groups` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `matches_tournamentId_fkey` FOREIGN KEY (`tournamentId`) REFERENCES `tournaments` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `matches`
--

LOCK TABLES `matches` WRITE;
/*!40000 ALTER TABLE `matches` DISABLE KEYS */;
INSERT INTO `matches` VALUES ('6f107fe5-5a58-48a1-82e7-1e18722be410','f348d568-6289-4a61-99cd-9a6c3296415f','d81351d3-842f-4290-8106-83534db41450','Championship Match 354416',NULL,'LIMITED_OVERS','Central Stadium',NULL,NULL,NULL,'2026-09-15 09:32:35.738',NULL,NULL,22,'REGISTRATION_OPEN',NULL,NULL,NULL,NULL,'2026-09-14 09:32:35.766','2026-09-14 09:32:35.766'),('79f687b6-4989-4adb-b840-90b58d5f60d9','f348d568-6289-4a61-99cd-9a6c3296415f','b514f269-8dfa-400c-9d45-75754d0700f6','Premier T20 Cup 413865',NULL,'FRIENDLY','Feroz Shah Kotla','Delhi',NULL,NULL,'2026-09-15 09:50:14.479',NULL,NULL,22,'REGISTRATION_OPEN',NULL,NULL,NULL,NULL,'2026-09-14 09:50:14.499','2026-09-14 09:50:14.499'),('8cd0afe7-f16e-47d3-9911-0512d10db72e','f348d568-6289-4a61-99cd-9a6c3296415f','0e654b0e-9e82-4fee-995d-96c7e03e3c0f','Championship Match 375412',NULL,'LIMITED_OVERS','Central Stadium',NULL,NULL,NULL,'2026-09-15 09:32:56.716',NULL,NULL,22,'REGISTRATION_OPEN',NULL,NULL,NULL,NULL,'2026-09-14 09:32:56.732','2026-09-14 09:32:56.732'),('eaaaf1d7-5c11-4594-bcdf-f2cf49cbcfc7','f348d568-6289-4a61-99cd-9a6c3296415f','8e1295f5-e07b-4e79-9abc-acb382f09031','Delhi Premier Clash Updated 490535','Exciting local cricket event','LEAGUE','Feroz Shah Kotla Ground','Delhi','Delhi','India','2026-09-15 09:34:51.239','2026-09-14 09:34:51.239','2026-09-14 21:34:51.239',22,'CANCELLED',NULL,NULL,NULL,NULL,'2026-09-14 09:34:51.252','2026-09-14 09:34:51.399');
/*!40000 ALTER TABLE `matches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'GENERAL',
  `isRead` tinyint(1) NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `metadata` json DEFAULT NULL,
  `updatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `notifications_userId_idx` (`userId`),
  KEY `notifications_type_idx` (`type`),
  KEY `notifications_isRead_idx` (`isRead`),
  CONSTRAINT `notifications_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES ('7e695711-10db-478f-9f93-24a1fb8ed97f','b514f269-8dfa-400c-9d45-75754d0700f6','Match Created Successfully','Your match \'Premier T20 Cup 413865\' has been created.','MATCH_UPDATE',0,'2026-09-14 09:50:14.512','{\"matchId\": \"79f687b6-4989-4adb-b840-90b58d5f60d9\"}','2026-09-14 09:50:14.512');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `orderId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `productId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  `price` double NOT NULL,
  PRIMARY KEY (`id`),
  KEY `order_items_orderId_idx` (`orderId`),
  KEY `order_items_productId_idx` (`productId`),
  CONSTRAINT `order_items_orderId_fkey` FOREIGN KEY (`orderId`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `order_items_productId_fkey` FOREIGN KEY (`productId`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `totalAmount` double NOT NULL,
  `status` enum('PENDING','PROCESSING','SHIPPED','DELIVERED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `orders_userId_idx` (`userId`),
  KEY `orders_status_idx` (`status`),
  CONSTRAINT `orders_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizer_profiles`
--

DROP TABLE IF EXISTS `organizer_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizer_profiles` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `organizationName` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `verificationStatus` enum('PENDING','VERIFIED','REJECTED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `organizer_profiles_userId_key` (`userId`),
  CONSTRAINT `organizer_profiles_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizer_profiles`
--

LOCK TABLES `organizer_profiles` WRITE;
/*!40000 ALTER TABLE `organizer_profiles` DISABLE KEYS */;
INSERT INTO `organizer_profiles` VALUES ('1245820b-26bf-4b81-9c1a-67259786f1f8','8e1295f5-e07b-4e79-9abc-acb382f09031','Org One Sports','Delhi','Delhi',NULL,NULL,'PENDING','2026-09-14 09:34:50.733','2026-09-14 09:34:50.733'),('1d168dfe-4506-45b0-a3c0-22400a2c33c7','143d7cb7-697b-4907-8ea4-26d5555af4f3','Ace Sports Academy Org','Bangalore','Karnataka',NULL,NULL,'PENDING','2026-09-14 09:44:10.085','2026-09-14 09:44:10.085'),('2776aebf-2f81-4a1b-b462-478485ea3683','0ec8ca92-b380-4891-b55f-e14d054e9410','Org Two Sports','Delhi','Delhi',NULL,NULL,'PENDING','2026-09-14 09:34:50.844','2026-09-14 09:34:50.844'),('3aa3e275-e79f-4b53-8e87-b61b159dba40','13d7b322-8e9d-4138-a6f4-631a23003301','Premier Sports League','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:31:36.627','2026-09-14 09:31:36.627'),('573949e2-5b41-433c-a8fb-cdb7b8ea9d81','b514f269-8dfa-400c-9d45-75754d0700f6','Notif League Org','Delhi','Delhi',NULL,NULL,'PENDING','2026-09-14 09:50:14.120','2026-09-14 09:50:14.120'),('5b1c7e1a-5ef7-42bb-a64e-1acc5025dd72','7d7672f8-ccf5-4f41-a1b9-9ec4a6691bfc','Premier Sports League','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:32:12.822','2026-09-14 09:32:12.822'),('737fa27a-9324-4fb6-8e26-87950acec0df','53f1c752-81fb-41ca-98b5-c918cd4f1f13','Arena Sports','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:39:11.793','2026-09-14 09:39:11.793'),('8f4bfdab-db15-4434-8378-58167c5ed933','0e654b0e-9e82-4fee-995d-96c7e03e3c0f','Premier Sports League','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:32:55.658','2026-09-14 09:32:55.658'),('97d7c696-ff29-4fcd-a835-ecc18e81ce78','adc1c2ba-898d-48d7-91da-847c67af8213','Premier Sports League','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:31:54.746','2026-09-14 09:31:54.746'),('98a28fed-a143-436a-9771-cf92c99b6ce3','ce9b4afc-05b6-4591-b170-a19d3dc7d706','Premier Sports League','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:32:21.920','2026-09-14 09:32:21.920'),('a082ce02-97ef-46f4-87e4-2e77b33ee6db','69d241a0-9a20-4ab7-a5e9-a08de3cd4d8d','Ace Sports Academy Org','Bangalore','Karnataka',NULL,NULL,'PENDING','2026-09-14 09:43:28.242','2026-09-14 09:43:28.242'),('a9fd62c9-59cd-4a6e-89a5-fe39f9d6697c','4cbadff7-9026-42cb-92cb-aa7cc5058832','Premier Sports League','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:32:07.602','2026-09-14 09:32:07.602'),('b94e238b-eb96-41d4-a749-48ff62aa4a51','08829402-4dde-42d8-b4b2-a715f47d9ab9','Ace Sports Academy Org','Bangalore','Karnataka',NULL,NULL,'PENDING','2026-09-14 09:44:32.042','2026-09-14 09:44:32.042'),('e5b99ef4-21dd-4107-bb59-b9ebcaa70269','d81351d3-842f-4290-8106-83534db41450','Premier Sports League','Mumbai','Maharashtra',NULL,NULL,'PENDING','2026-09-14 09:32:34.727','2026-09-14 09:32:34.727');
/*!40000 ALTER TABLE `organizer_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `player_achievements`
--

DROP TABLE IF EXISTS `player_achievements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_achievements` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `playerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `achievementId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `progress` int NOT NULL DEFAULT '0',
  `claimedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `player_achievements_playerId_achievementId_key` (`playerId`,`achievementId`),
  KEY `player_achievements_playerId_idx` (`playerId`),
  KEY `player_achievements_achievementId_idx` (`achievementId`),
  CONSTRAINT `player_achievements_achievementId_fkey` FOREIGN KEY (`achievementId`) REFERENCES `achievements` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `player_achievements_playerId_fkey` FOREIGN KEY (`playerId`) REFERENCES `player_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `player_achievements`
--

LOCK TABLES `player_achievements` WRITE;
/*!40000 ALTER TABLE `player_achievements` DISABLE KEYS */;
/*!40000 ALTER TABLE `player_achievements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `player_profiles`
--

DROP TABLE IF EXISTS `player_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_profiles` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dateOfBirth` datetime(3) DEFAULT NULL,
  `gender` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `profileImage` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bio` text COLLATE utf8mb4_unicode_ci,
  `preferredSport` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `experience` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `player_profiles_userId_key` (`userId`),
  CONSTRAINT `player_profiles_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `player_profiles`
--

LOCK TABLES `player_profiles` WRITE;
/*!40000 ALTER TABLE `player_profiles` DISABLE KEYS */;
INSERT INTO `player_profiles` VALUES ('01fc434e-2c48-4b50-bad4-f7dce0ffb0ad','b763c02f-80b8-45c2-b25d-50c971f44016',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:39:12.037','2026-09-14 09:39:12.037'),('15668d1a-c7f0-4fdb-b10e-dc05231a3b76','bdf46f77-ca86-4f0f-be34-92a3b77cf6ec',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:31:55.133','2026-09-14 09:31:55.133'),('1d8efbeb-bcc6-42af-a50b-a120818a7913','e8ebe8a8-5255-4c0b-985f-bb82bb945d89',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:31:37.020','2026-09-14 09:31:37.020'),('3167070d-fdd9-4c11-8495-7bc81b0b8d92','e1bc0053-cb39-4c99-a767-7ea0e525bb09',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:07.793','2026-09-14 09:32:07.793'),('328fcf14-5c7f-41ba-9f48-e6bd8f3df495','27d44630-7fdd-4782-8285-88443456d435',NULL,NULL,'Bangalore','Karnataka',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:44:32.238','2026-09-14 09:44:32.238'),('3b4d565c-2606-49cb-aaf2-6aa75c035b1a','27c468df-5c5a-4bb6-95a1-0bcab8c68802',NULL,NULL,'Delhi','Delhi',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:50:14.245','2026-09-14 09:50:14.245'),('40232c72-3bd3-4ddf-b5ec-5457c729d54f','faa51f89-6dfa-4ba6-840f-6f7eca84a5d4',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:30:08.007','2026-09-14 09:30:08.007'),('46949533-17c4-40f4-b00b-5ed9b492424e','03dce011-d6ac-452e-9204-8d7dfa96f36d',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:22.126','2026-09-14 09:32:22.126'),('5356cc0f-dc26-4725-bbce-c442e8be8d62','15854738-015d-4982-87a7-b685b8dffc81',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:56.041','2026-09-14 09:32:56.041'),('57e5f08d-0fe3-49e9-87b0-16f84ec3df79','5241a2f5-e444-4567-97e1-82732100473f',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:31:54.943','2026-09-14 09:31:54.943'),('5c90da6f-a2f2-4fa5-a8ba-ed322fe2c20f','4ed3ed8f-0d27-424a-9ed8-bb74a969dfe4',NULL,NULL,'Delhi','Delhi',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:34:50.942','2026-09-14 09:34:50.942'),('5d2b28f5-a082-4c25-9bbd-b0d165586c7a','988f6aa8-bc13-48cd-a73e-063c5869e154',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:07.982','2026-09-14 09:32:07.982'),('60222776-d3ae-4256-94e1-5bb22abaf51e','3e2e9bcc-c602-453a-a41f-5c1a5a86c1dd',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:35.112','2026-09-14 09:32:35.112'),('8bd7e402-8c1b-4ac9-a633-b1db28605c3d','339eb721-9258-444e-99a5-d46189eae4ce',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:23:12.182','2026-09-14 09:23:12.182'),('8cb604ec-008c-4666-8be3-775bf2b8b4ef','8185f6b4-ceee-49da-9977-07f921ae9fd5',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:30:18.267','2026-09-14 09:30:18.267'),('9b7a9791-6a01-4c93-a62c-e661eb6dcfe4','b218574a-14cf-4b0e-94d3-82b28b3e36ec',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-13 18:29:14.597','2026-09-13 18:29:14.597'),('a908302d-ba77-42a9-9476-5167508b004a','d5237dfa-2f64-4af2-b922-f66f0b1c06e8',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:22:01.630','2026-09-14 09:22:01.630'),('ae58b00a-b940-468f-8d15-c6b2da10b77e','577fb029-bce6-4ad2-998a-a680c371da71',NULL,NULL,'Bangalore','Karnataka',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:44:10.301','2026-09-14 09:44:10.301'),('c2e9adc9-94c5-47a4-8834-983d39e49b01','1a362270-b472-4d9c-b411-ef036aef1d8b',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:22:48.186','2026-09-14 09:22:48.186'),('c6c43880-6723-47ca-abd8-05168fb7884a','18257e1c-e21d-46d0-85bd-7c698e83e80a',NULL,NULL,'Bangalore','Karnataka',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:43:28.464','2026-09-14 09:43:28.464'),('ca69f437-4a16-4551-9123-31f1cf27782a','1af37faf-0cca-4987-9676-0a98f8bcb781',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-13 18:19:49.565','2026-09-13 18:19:49.565'),('d90388a4-29e8-4111-9d8b-0d58ae39069a','ad66d5f9-e859-46ff-9bf0-32798a88365c',NULL,NULL,'Bengaluru','Karnataka',NULL,NULL,'Verified Sports Enthusiast & Football Player',NULL,NULL,'2026-09-14 09:27:32.530','2026-09-14 09:27:32.706'),('dc0b64d9-79ff-4f5d-8dea-746571120ab0','0f23061e-7bf7-4e21-9ce5-c03951127c15',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:34.921','2026-09-14 09:32:34.921'),('dcbac7a1-19f8-4d69-a542-e9e5317a714b','a088f6ba-62f0-4ad7-866b-21600e74dc05',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:22.315','2026-09-14 09:32:22.315'),('df1d17ad-51a1-45b6-9ac2-4e5bf783fc0a','7eb1b993-bdad-4a26-ad0b-95f41335f265',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:23:26.244','2026-09-14 09:23:26.244'),('e01a7284-fd57-487b-836e-dbe6a6cdd8a8','7d6a4ead-b5c4-467a-9510-66a4cf837052',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:39:11.929','2026-09-14 09:39:11.929'),('e1fd4ce7-bb12-4ef2-bc72-1d79a5b7afc1','42031727-182d-4e06-ae20-f4de3f6fe498',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:32:55.854','2026-09-14 09:32:55.854'),('f0512bc4-14cf-4180-9aae-d86d7a77267f','8e074cc4-a0ce-459d-8833-954137eac945',NULL,NULL,'Mumbai','Maharashtra',NULL,NULL,NULL,NULL,NULL,'2026-09-14 09:31:36.830','2026-09-14 09:31:36.830');
/*!40000 ALTER TABLE `player_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `player_statistics`
--

DROP TABLE IF EXISTS `player_statistics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_statistics` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `playerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `matchesPlayed` int NOT NULL DEFAULT '0',
  `wins` int NOT NULL DEFAULT '0',
  `losses` int NOT NULL DEFAULT '0',
  `draws` int NOT NULL DEFAULT '0',
  `runs` int NOT NULL DEFAULT '0',
  `wickets` int NOT NULL DEFAULT '0',
  `goals` int NOT NULL DEFAULT '0',
  `assists` int NOT NULL DEFAULT '0',
  `points` int NOT NULL DEFAULT '0',
  `cleanSheets` int NOT NULL DEFAULT '0',
  `hatTricks` int NOT NULL DEFAULT '0',
  `streak` int NOT NULL DEFAULT '0',
  `customStats` json DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `player_statistics_playerId_sportId_key` (`playerId`,`sportId`),
  KEY `player_statistics_playerId_idx` (`playerId`),
  KEY `player_statistics_sportId_idx` (`sportId`),
  CONSTRAINT `player_statistics_playerId_fkey` FOREIGN KEY (`playerId`) REFERENCES `player_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `player_statistics_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `player_statistics`
--

LOCK TABLES `player_statistics` WRITE;
/*!40000 ALTER TABLE `player_statistics` DISABLE KEYS */;
/*!40000 ALTER TABLE `player_statistics` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` double NOT NULL,
  `stock` int NOT NULL DEFAULT '0',
  `imageUrl` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `status` enum('ACTIVE','INACTIVE','OUT_OF_STOCK') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `products_category_idx` (`category`),
  KEY `products_status_idx` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `refresh_sessions`
--

DROP TABLE IF EXISTS `refresh_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `refresh_sessions` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `userId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenHash` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiresAt` datetime(3) NOT NULL,
  `revokedAt` datetime(3) DEFAULT NULL,
  `ipAddress` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `userAgent` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `refresh_sessions_tokenHash_key` (`tokenHash`),
  KEY `refresh_sessions_userId_idx` (`userId`),
  KEY `refresh_sessions_expiresAt_idx` (`expiresAt`),
  KEY `refresh_sessions_revokedAt_idx` (`revokedAt`),
  CONSTRAINT `refresh_sessions_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `refresh_sessions`
--

LOCK TABLES `refresh_sessions` WRITE;
/*!40000 ALTER TABLE `refresh_sessions` DISABLE KEYS */;
INSERT INTO `refresh_sessions` VALUES ('07700a80-5d17-44ab-ac6f-192e075552e7','26bb02d1-9287-4323-b73d-ee98f57cd9ad','04e51350377f6ed0da3dcefc22e845e32c7bf8a92b1f8be849935bacf6dc68d9','2026-09-21 09:27:32.411',NULL,'::1',NULL,'2026-09-14 09:27:32.420','2026-09-14 09:27:32.420'),('0859e93d-5e25-4038-9912-6adc0e92d55a','a088f6ba-62f0-4ad7-866b-21600e74dc05','b94d7ce439528ec90addb6f188c2ce31a7f6001ef46b021f8dd788f4cafe7297','2026-09-21 09:32:22.321',NULL,'::1','node','2026-09-14 09:32:22.328','2026-09-14 09:32:22.328'),('08b0372d-087a-4d54-8462-4a483d624e3a','e1bc0053-cb39-4c99-a767-7ea0e525bb09','f36fd665b589771dfb92f04a93d8b8bba1bce1235b128094e7247921b02289fb','2026-09-21 09:32:07.800',NULL,'::1','node','2026-09-14 09:32:07.807','2026-09-14 09:32:07.807'),('090e3fab-ff10-4bfc-a582-d826e120bdb7','26bb02d1-9287-4323-b73d-ee98f57cd9ad','d33172a17151fc88dc09531543a1ffb378bf0bbc7affe6a2073304b5c97edc74','2026-09-20 18:19:42.263',NULL,'::1',NULL,'2026-09-13 18:19:42.265','2026-09-13 18:19:42.265'),('0a2c8209-5135-4251-9906-cf1f6cc8df69','26bb02d1-9287-4323-b73d-ee98f57cd9ad','be0b7998d3b02daed5db63054bee8ccb37e8d2220d4ce6a36066fce2e18f5587','2026-09-20 17:10:52.506','2026-09-13 17:28:40.801','::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-13 17:10:52.507','2026-09-13 17:28:40.814'),('0cf87126-700d-486a-bcbb-3da5f83b2807','ad66d5f9-e859-46ff-9bf0-32798a88365c','4c0ef383cb21f7a8f4f6e296098717119ddace88007986ace13585be153119ab','2026-09-21 09:27:32.530',NULL,'::1',NULL,'2026-09-14 09:27:32.538','2026-09-14 09:27:32.538'),('124f87e0-0661-4a76-af79-9c9a30d0929f','b763c02f-80b8-45c2-b25d-50c971f44016','ba767e3a25111c975db1f0240a8ed2ff7bb9ee4e06a9b3a565f91efc40f2b3fd','2026-09-21 09:39:12.036',NULL,'::1','node','2026-09-14 09:39:12.043','2026-09-14 09:39:12.043'),('15f25788-638e-42cb-9fca-b234eea565be','b218574a-14cf-4b0e-94d3-82b28b3e36ec','bfdf70ffca271bc92858a29407ac4655c8b247d752b74b7dce15d582cedda30d','2026-09-20 18:29:14.614',NULL,'::1',NULL,'2026-09-13 18:29:14.615','2026-09-13 18:29:14.615'),('1606cfdf-fe87-48fe-8f73-c33cd8684075','15854738-015d-4982-87a7-b685b8dffc81','0ee08228726382fef4b12a273e5d3e30981f1840c2e26cdcd67d0c70550062aa','2026-09-21 09:32:56.059',NULL,'::1','node','2026-09-14 09:32:56.067','2026-09-14 09:32:56.067'),('192b78bc-ef92-4ad7-82e2-78d8025d35f3','26bb02d1-9287-4323-b73d-ee98f57cd9ad','8953307f1e433085cbf6e8f0450a6144078c92a7487d3eacdd9eb5860d8e4604','2026-09-21 10:15:54.438',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-14 10:15:54.442','2026-09-14 10:15:54.442'),('1fc1c253-3cba-4101-a97f-af9b5369c29c','339eb721-9258-444e-99a5-d46189eae4ce','0a4b5d42060914eb7ee83e8e983130a0929ec3e5728c40cd171a89072174c604','2026-09-21 09:23:12.187','2026-09-14 09:23:12.386','::1',NULL,'2026-09-14 09:23:12.188','2026-09-14 09:23:12.388'),('2634abdc-4fee-43dd-ad7a-4f190b9d6580','fdd798be-44e2-4f08-83be-08cf3e5eb469','dc0f0f0593fd81b371a50e2c90793eca0a2d1dfe569d2a77e822195618af24df','2026-09-21 09:44:10.490',NULL,'::1','node','2026-09-14 09:44:10.492','2026-09-14 09:44:10.492'),('26cb86b3-88d2-43c2-bcdb-adf74e69bbf4','69d241a0-9a20-4ab7-a5e9-a08de3cd4d8d','834c92f37267386a5d6d32df474719eabeac41ecae17dfabb4f935a1d88d4e59','2026-09-21 09:43:28.254',NULL,'::1','node','2026-09-14 09:43:28.256','2026-09-14 09:43:28.256'),('2783ff60-43d7-4684-aff1-96d26e980106','988f6aa8-bc13-48cd-a73e-063c5869e154','2b450ea321e776bdf3b48ac6caaf1153c25bb5131cf5c8ae822813336784d7d5','2026-09-21 09:32:07.986',NULL,'::1','node','2026-09-14 09:32:07.993','2026-09-14 09:32:07.993'),('2aac9ae5-51cb-47e6-aeba-f63ebe5b22ed','13d7b322-8e9d-4138-a6f4-631a23003301','20573e28a8e7dc308473780c8e3de7c912201e6551dcc9608797ac4ef200662f','2026-09-21 09:31:36.637',NULL,'::1','node','2026-09-14 09:31:36.644','2026-09-14 09:31:36.644'),('2e6dd70b-0b4a-43a8-b195-f55e808a2d90','03dce011-d6ac-452e-9204-8d7dfa96f36d','629dca826b14973764e887949912ded6f926d57d0cff559daec4f3b08eca020c','2026-09-21 09:32:22.131',NULL,'::1','node','2026-09-14 09:32:22.138','2026-09-14 09:32:22.138'),('3502b4aa-c136-45b4-a204-9fb196d23e3f','4cbadff7-9026-42cb-92cb-aa7cc5058832','9e3f73628a41afa5f4e1fe468ba41c8c6e7cab0d107eb20e18b08a2cdfc337a2','2026-09-21 09:32:08.163',NULL,'::1','node','2026-09-14 09:32:08.171','2026-09-14 09:32:08.171'),('38460439-1cd1-421f-b260-57210cc5189a','53f1c752-81fb-41ca-98b5-c918cd4f1f13','6114f9b6a9512e489d1cfb01b346c49f518703e3fc263dd40fbea22e60b99995','2026-09-21 09:39:11.811',NULL,'::1','node','2026-09-14 09:39:11.824','2026-09-14 09:39:11.824'),('3929e361-83f5-437d-93d5-ad155c3bd0fc','5b3a2a0b-a044-4c7f-a677-91f5db5b40f4','8f92f467394ff90390053bb942f255fc182ddd620b6d1375453df1d316adc926','2026-09-21 09:43:28.652',NULL,'::1','node','2026-09-14 09:43:28.654','2026-09-14 09:43:28.654'),('394a1a97-3406-420b-9779-3ea017b0e808','4cbadff7-9026-42cb-92cb-aa7cc5058832','1c7302045285722cb36144d3cd510497a41c1b1458db4249c5bc3e18e88ee67f','2026-09-21 09:32:07.608',NULL,'::1','node','2026-09-14 09:32:07.615','2026-09-14 09:32:07.615'),('3a811f9f-20a9-4c7a-8a7b-24ea24ec14b4','0e654b0e-9e82-4fee-995d-96c7e03e3c0f','e444b2c42107931ce0ba9d3e5594948f28f58357191b7091cde67c33e8cb1dc7','2026-09-21 09:32:56.240',NULL,'::1','node','2026-09-14 09:32:56.248','2026-09-14 09:32:56.248'),('3ba7579f-c858-4f4e-ad72-6e358dd48968','26bb02d1-9287-4323-b73d-ee98f57cd9ad','a4cd2fae2da14761caa78d70fa4ec35d426eefdb6f5c41cd00ee18ef4284a05f','2026-09-20 18:19:49.484',NULL,'::1',NULL,'2026-09-13 18:19:49.486','2026-09-13 18:19:49.486'),('3bbefb0b-fbb6-4af3-a6ce-ff11a4dfe7ba','b514f269-8dfa-400c-9d45-75754d0700f6','adac1c049107aea7eb19dc8d7f47c3f30a0de153f615eb56121ea9225e3591d0','2026-09-21 09:50:14.358',NULL,'::1','node','2026-09-14 09:50:14.360','2026-09-14 09:50:14.360'),('3cfcafa4-b0a0-4279-b714-20313ddae73e','26bb02d1-9287-4323-b73d-ee98f57cd9ad','473d240170a48aa8a342cf6f0ce9bb3e16e8370409e9bc3dc2412cac9aff57c8','2026-09-20 18:29:14.449',NULL,'::1',NULL,'2026-09-13 18:29:14.451','2026-09-13 18:29:14.451'),('3e7b88aa-c78c-42dd-8f77-50bcea59b63c','26bb02d1-9287-4323-b73d-ee98f57cd9ad','fcbfc0db88d1d16fc8ff02d2fed191b26e61cddd2d000d2ba53693eee98750bf','2026-09-21 10:14:47.803','2026-09-14 10:15:34.775','::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-14 10:14:47.808','2026-09-14 10:15:34.790'),('4d9103c1-ccb8-4243-bad2-8a6887968f98','08829402-4dde-42d8-b4b2-a715f47d9ab9','5e251158e48c61df455d52859b79d941cdcdbf2157f28c253b861459df8cb469','2026-09-21 09:44:32.335',NULL,'::1','node','2026-09-14 09:44:32.337','2026-09-14 09:44:32.337'),('4e562903-50b0-4f2f-b631-0eed275b2f5b','18257e1c-e21d-46d0-85bd-7c698e83e80a','070b1fc3135d378944418c243bfc943902ffce933601ea07882d2cbbde3d98a3','2026-09-21 09:43:28.470',NULL,'::1','node','2026-09-14 09:43:28.472','2026-09-14 09:43:28.472'),('4f4cfb54-97c7-4e60-a1d8-4a879f945c32','5241a2f5-e444-4567-97e1-82732100473f','d66ddcbecc9924b74fccdb8d1bc42da41bc989f8bb536a73c3f0b6a7661a3c9e','2026-09-21 09:31:55.497',NULL,'::1','node','2026-09-14 09:31:55.504','2026-09-14 09:31:55.504'),('4fb92b20-0203-4321-b0f9-614ff649bb3d','26bb02d1-9287-4323-b73d-ee98f57cd9ad','7cd03104b0841648aa3637fff7349c87558047ab0665b51b51c7a72e3cefc50a','2026-09-21 10:09:24.853',NULL,NULL,NULL,'2026-09-14 10:09:24.859','2026-09-14 10:09:24.859'),('52400930-280d-4cd8-830e-16a387b26548','4ed3ed8f-0d27-424a-9ed8-bb74a969dfe4','067fd33e0b265121da657be3c0055cb39af8397057c94dcf72e873e9ee77b470','2026-09-21 09:34:51.223',NULL,'::1','node','2026-09-14 09:34:51.225','2026-09-14 09:34:51.225'),('56f37b97-db00-497e-b7e3-e48b4ec71806','577fb029-bce6-4ad2-998a-a680c371da71','f560133f67b66df1f52f6ea675fa1cc748cb9fcdbd7451e83e990b94f55f1533','2026-09-21 09:44:10.584',NULL,'::1','node','2026-09-14 09:44:10.586','2026-09-14 09:44:10.586'),('58ba8284-691a-4ceb-8995-79624bd97aff','0f23061e-7bf7-4e21-9ce5-c03951127c15','421d29b225db5237c56110662282e56594f0f68ac1bab504703cfa224aa8b540','2026-09-21 09:32:35.485',NULL,'::1','node','2026-09-14 09:32:35.492','2026-09-14 09:32:35.492'),('5a529d3f-1017-418d-9355-93166e387c85','0ec8ca92-b380-4891-b55f-e14d054e9410','5a23c76fea9fe7113b0eb429db98a85c9c91197eb34fc44a1ccdc82e52c33167','2026-09-21 09:34:51.130',NULL,'::1','node','2026-09-14 09:34:51.132','2026-09-14 09:34:51.132'),('5fbf987b-532b-4203-82c5-f7b975b62190','7d6a4ead-b5c4-467a-9510-66a4cf837052','c90a81ac04d2f21878c39c0a6ff8832bddd61fd9d13e2faa75d76f9e5459aa26','2026-09-21 09:39:11.930',NULL,'::1','node','2026-09-14 09:39:11.937','2026-09-14 09:39:11.937'),('6029b4a4-d03e-48e0-9a71-d40883a4acff','8e1295f5-e07b-4e79-9abc-acb382f09031','dd8ecf4f5c75e773abc850d44cf57cc2e0dcb11a8d3b5c6e98e8419b81aaaba1','2026-09-21 09:34:51.041',NULL,'::1','node','2026-09-14 09:34:51.043','2026-09-14 09:34:51.043'),('615e9743-06f8-412b-aca5-74cd3eb268d9','26bb02d1-9287-4323-b73d-ee98f57cd9ad','a17482e80654a1d29f5d36c0717ee667306c1d5a5a1358edea7afcf37ba2cd62','2026-09-20 16:47:41.834','2026-09-13 17:10:49.816','127.0.0.1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-13 16:47:41.843','2026-09-13 17:10:49.818'),('61af4ed4-d537-49a3-92c4-24f17c85268f','1af37faf-0cca-4987-9676-0a98f8bcb781','9fc3d4eec83da5151abccec411660a78682a22af3376cd8c37647e8124d65170','2026-09-20 18:19:49.570',NULL,'::1',NULL,'2026-09-13 18:19:49.571','2026-09-13 18:19:49.571'),('68fab0bf-4101-4c95-8fec-104797bac8d1','4ed3ed8f-0d27-424a-9ed8-bb74a969dfe4','776c9ffc4e6150cd7200b455090824bfbbdd7b3c9f68dd50233942786109de69','2026-09-21 09:34:50.948',NULL,'::1','node','2026-09-14 09:34:50.950','2026-09-14 09:34:50.950'),('69716321-080c-4621-b24b-1e3fe5729c2a','d81351d3-842f-4290-8106-83534db41450','23d699717dca077793916bf90c225801e5e528283d32ab2c88790fc67df2c535','2026-09-21 09:32:34.738',NULL,'::1','node','2026-09-14 09:32:34.746','2026-09-14 09:32:34.746'),('6ceac138-fb60-468b-8547-40727c3ac7b6','ce9b4afc-05b6-4591-b170-a19d3dc7d706','f730304c0cae7495756a0b9aa7a1b74ceb13ad5f77d69f43c0b234cf6bbb09c8','2026-09-21 09:32:21.940',NULL,'::1','node','2026-09-14 09:32:21.948','2026-09-14 09:32:21.948'),('6f3bdbbf-f91b-4791-8f9d-f77ec774266b','42031727-182d-4e06-ae20-f4de3f6fe498','1235e86d466218759588061323c04e140f2206df86607c498b9f8b320676d163','2026-09-21 09:32:56.412',NULL,'::1','node','2026-09-14 09:32:56.419','2026-09-14 09:32:56.419'),('6fc8570b-ecb0-46ca-96aa-4f9d4985284d','26bb02d1-9287-4323-b73d-ee98f57cd9ad','a52aba0991d35e0b0f996f00a0f3d9b6f326f418d6296147f30952da7de0170d','2026-09-20 18:26:32.683',NULL,NULL,NULL,'2026-09-13 18:26:32.684','2026-09-13 18:26:32.684'),('74228c21-97c9-41f5-9ea4-86001756e6cd','26bb02d1-9287-4323-b73d-ee98f57cd9ad','651ba7e4b18f9a99227102e90482226e7084a152684cb75d54f236f25cf3a350','2026-09-21 09:30:18.076',NULL,'::1',NULL,'2026-09-14 09:30:18.083','2026-09-14 09:30:18.083'),('746c63fc-8f3e-478a-b976-de9761dcb376','988f6aa8-bc13-48cd-a73e-063c5869e154','6eb8581b2eb3be0c11e9b43cbb078f7a6d75a575eeccc01c96fb2517d1bc380d','2026-09-21 09:32:08.530',NULL,'::1','node','2026-09-14 09:32:08.536','2026-09-14 09:32:08.536'),('74a6c7c2-2914-4c74-9abf-b646eec61628','0ec8ca92-b380-4891-b55f-e14d054e9410','3e7bb657cf69aad650c05e1813db1bc9e94bb44cffb6c9a45671b1ba9249aa7b','2026-09-21 09:34:50.850',NULL,'::1','node','2026-09-14 09:34:50.851','2026-09-14 09:34:50.851'),('77ecb0d9-cb14-4a10-9eb9-9d62c95cff4d','15854738-015d-4982-87a7-b685b8dffc81','f59fd823ef821fc8541eab77440500f0318f34199d6780ab11c3fc7c1da03acc','2026-09-21 09:32:56.583',NULL,'::1','node','2026-09-14 09:32:56.591','2026-09-14 09:32:56.591'),('78f24a70-e7d4-480e-819c-c0cfadbb6a6e','ce9b4afc-05b6-4591-b170-a19d3dc7d706','09af76563fe07ece967c4596b36b6e0500b2ef2fb7500c41097496c226d6cc84','2026-09-21 09:32:22.500',NULL,'::1','node','2026-09-14 09:32:22.508','2026-09-14 09:32:22.508'),('7b8256c9-a4e3-4157-8075-f25da96768d1','faa51f89-6dfa-4ba6-840f-6f7eca84a5d4','02bc5851f3ab75ec661a324684937eb512ead1dff521f97c4e4487658b02a0bc','2026-09-21 09:30:08.014',NULL,'::1',NULL,'2026-09-14 09:30:08.020','2026-09-14 09:30:08.020'),('7e655eb7-3c13-4f25-adc1-7e83f4be4463','e8ebe8a8-5255-4c0b-985f-bb82bb945d89','ed6698c7708d89494c0686967f4faff2204d5c9ab2f8b5f54a0c1c8520f01bc4','2026-09-21 09:31:37.032',NULL,'::1','node','2026-09-14 09:31:37.040','2026-09-14 09:31:37.040'),('8515d350-636e-4162-94f0-f2b72cee2b16','7d7672f8-ccf5-4f41-a1b9-9ec4a6691bfc','d01a858605bd2383aba70560d82acd0dc5247155c9aa49a894e05b5a24d76ea7','2026-09-21 09:32:12.828',NULL,'::1','node','2026-09-14 09:32:12.835','2026-09-14 09:32:12.835'),('869e4514-7ab7-47be-92e9-e27b80ccf27f','26bb02d1-9287-4323-b73d-ee98f57cd9ad','8154100726f3bf30fde847bf79e08ded3363f4be0ff606efb45716b0ef02fc9f','2026-09-20 18:26:34.930','2026-09-14 10:09:24.877','::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-13 18:26:34.932','2026-09-14 10:09:24.881'),('86d51343-728a-4fd7-91cf-6820e15683d0','a7a77b6e-3503-483e-a7a3-ad4bca320d84','99b2c0b440827f8587feacda8a322bfe2ffed2515d0c75111c02155e93305843','2026-09-21 09:44:32.428',NULL,'::1','node','2026-09-14 09:44:32.430','2026-09-14 09:44:32.430'),('89cb08c4-cb7d-4ce2-9225-84d1098a86bf','0e654b0e-9e82-4fee-995d-96c7e03e3c0f','cbc187e5e0a225ecd204276cbb23d82c59dad7aef18fac3abab4390cbe5f8ae4','2026-09-21 09:32:55.669',NULL,'::1','node','2026-09-14 09:32:55.676','2026-09-14 09:32:55.676'),('8b3971f6-f115-4b6b-931b-c24a4d560e2d','7eb1b993-bdad-4a26-ad0b-95f41335f265','a1bf16c87d8525de9c96945855395d60ae654396745aa1c8080addb1203a08ef','2026-09-21 09:23:26.254',NULL,'::1',NULL,'2026-09-14 09:23:26.261','2026-09-14 09:23:26.261'),('8e0044e8-49d6-4ddf-9c20-6e376b25fc23','3e2e9bcc-c602-453a-a41f-5c1a5a86c1dd','68be8ebff93fb10b3cd760291bd9455d023ca4d96828ae11dada8c13d262e5e6','2026-09-21 09:32:35.672',NULL,'::1','node','2026-09-14 09:32:35.680','2026-09-14 09:32:35.680'),('919f6125-38df-47a3-9c0c-0f5ce5d6214d','26bb02d1-9287-4323-b73d-ee98f57cd9ad','bd3f7bff425fa12ef15552f7d21f1b3324bfaca579ea47e4a6f97900c5a2333a','2026-09-20 17:10:49.861',NULL,NULL,NULL,'2026-09-13 17:10:49.863','2026-09-13 17:10:49.863'),('95038ece-5067-4ea0-9e08-62b26c87fd73','7d6a4ead-b5c4-467a-9510-66a4cf837052','be68607644cfa2170c9f0afc43cb9da57e69189e1c6603b3a7266e5e9bb9707c','2026-09-21 09:39:12.215',NULL,'::1','node','2026-09-14 09:39:12.222','2026-09-14 09:39:12.222'),('9a30860a-6f64-4d29-beec-a7cd5e15749d','27c468df-5c5a-4bb6-95a1-0bcab8c68802','550be297a0b027faf64d9bd3ef720e2d671a436c86212dc6a0af703adcb5564e','2026-09-21 09:50:14.455',NULL,'::1','node','2026-09-14 09:50:14.457','2026-09-14 09:50:14.457'),('9b216072-e7f8-4d26-8a77-ab1aad25a18e','143d7cb7-697b-4907-8ea4-26d5555af4f3','c879f3b579d76abec2bbbfc5c0a0350d0031eef8acd60deb51210c8d601bbcdf','2026-09-21 09:44:10.098',NULL,'::1','node','2026-09-14 09:44:10.100','2026-09-14 09:44:10.100'),('9ece8c18-59d2-4f62-a240-af0934986f3f','d81351d3-842f-4290-8106-83534db41450','8f0c3c40859fe3db99285b74832acbe773ef989c5461843c94fb1dafff261c6b','2026-09-21 09:32:35.295',NULL,'::1','node','2026-09-14 09:32:35.303','2026-09-14 09:32:35.303'),('9f19e9d9-f727-459d-ac1b-c3367560c45b','bdf46f77-ca86-4f0f-be34-92a3b77cf6ec','eca26cc56eb9eb44f47745047944301c285f71dd3e5a9d167e1442fd880d048f','2026-09-21 09:31:55.144',NULL,'::1','node','2026-09-14 09:31:55.151','2026-09-14 09:31:55.151'),('a9ca2c10-3398-4bfa-9da4-53522f841c3a','7eb1b993-bdad-4a26-ad0b-95f41335f265','ab79680d384327ba307dd50123bef916922de98771bba8b0f92fa63deb7c6af4','2026-09-21 09:23:26.363','2026-09-14 09:23:26.470','::1',NULL,'2026-09-14 09:23:26.366','2026-09-14 09:23:26.472'),('ad477454-a0db-43b5-8a39-8197f3c1157e','8185f6b4-ceee-49da-9977-07f921ae9fd5','76ae99d012fd9df7b44508d63ab17f944529dd1d71620334d5de6d6b38b4684e','2026-09-21 09:30:18.274',NULL,'::1',NULL,'2026-09-14 09:30:18.280','2026-09-14 09:30:18.280'),('b6ae3b54-51bf-4ea6-8b1d-51dd954dddd4','b763c02f-80b8-45c2-b25d-50c971f44016','2b81f13744ba22f7ebf116d3b6e0ab62fd342177b7fdba2cafd61e7f8be54670','2026-09-21 09:39:12.307',NULL,'::1','node','2026-09-14 09:39:12.314','2026-09-14 09:39:12.314'),('bc87de2b-d890-4219-938f-c87953c71786','03dce011-d6ac-452e-9204-8d7dfa96f36d','0ead6ebd0a05be46c2d6d13c8f9c7992596300d9a185540673dd99b337040976','2026-09-21 09:32:22.677',NULL,'::1','node','2026-09-14 09:32:22.684','2026-09-14 09:32:22.684'),('c21e787c-1eb3-45ba-a4f8-1a6864a210eb','adc1c2ba-898d-48d7-91da-847c67af8213','1e1a1fc8b520162aad3c1933a7fa7569947e65f6533f4a7f84c266ff93fc87f9','2026-09-21 09:31:55.324',NULL,'::1','node','2026-09-14 09:31:55.331','2026-09-14 09:31:55.331'),('c344606b-6204-4c09-8065-65f028292cd5','18257e1c-e21d-46d0-85bd-7c698e83e80a','0a86cc7fc250bb937c8fff54244c62968bd40c222bef378d2a89a976b3dce011','2026-09-21 09:43:28.743',NULL,'::1','node','2026-09-14 09:43:28.746','2026-09-14 09:43:28.746'),('c59d730d-3de4-4dcb-b9e9-5f14d2b202b1','bdf46f77-ca86-4f0f-be34-92a3b77cf6ec','40ebca6b76183831bcb4102813d363ddccd3419312e45329b827211da68763f0','2026-09-21 09:31:55.670',NULL,'::1','node','2026-09-14 09:31:55.692','2026-09-14 09:31:55.692'),('ca7fbfe3-f479-4d02-b47e-36bad040d9f5','577fb029-bce6-4ad2-998a-a680c371da71','5c8d95505610b9f55c92cb2dbd722e9b23e699a671ab9b367a199872de93fe20','2026-09-21 09:44:10.309',NULL,'::1','node','2026-09-14 09:44:10.311','2026-09-14 09:44:10.311'),('cbb7b8c4-f535-4e57-b6a6-64a7e970035a','26bb02d1-9287-4323-b73d-ee98f57cd9ad','4caac98f2a7e916e6cc78021f470ccba3968be794f7e9d9c923590adfe1c1949','2026-09-20 17:28:40.844',NULL,NULL,NULL,'2026-09-13 17:28:40.858','2026-09-13 17:28:40.858'),('cdc56b78-0a5e-4cad-921e-106551f8da1c','8e074cc4-a0ce-459d-8833-954137eac945','46d184ec767f335debbab43cc705db5353b7a41f1e118e89ad878b2dd3f300e1','2026-09-21 09:31:36.835',NULL,'::1','node','2026-09-14 09:31:36.843','2026-09-14 09:31:36.843'),('ce82f882-737e-4e6b-9723-c11bd2da71c8','a088f6ba-62f0-4ad7-866b-21600e74dc05','542904128f2417b092782904c33f01fbe7a72acceadf7cace04cd91ba28a3b3b','2026-09-21 09:32:22.860',NULL,'::1','node','2026-09-14 09:32:22.867','2026-09-14 09:32:22.867'),('cfec67d4-3633-481c-8c7a-019b3dd26baa','27d44630-7fdd-4782-8285-88443456d435','a81e3c25e9499e406c61db8fc12efd60412e4dc26e4c4de5c97831795a77cd56','2026-09-21 09:44:32.243',NULL,'::1','node','2026-09-14 09:44:32.245','2026-09-14 09:44:32.245'),('d6b4f998-fd7c-4910-ba31-f7c4d6c697ce','adc1c2ba-898d-48d7-91da-847c67af8213','52bb01bdfa886fdc1ab4f0b9bc8a203f59d206517b62250b3ca92dc0de068435','2026-09-21 09:31:54.755',NULL,'::1','node','2026-09-14 09:31:54.762','2026-09-14 09:31:54.762'),('d7652332-8f7a-4731-a86c-4a1dadc8922a','a7a77b6e-3503-483e-a7a3-ad4bca320d84','f574403e45b9185afead0ed43bc5ae453965d834a75853964147426755a0900f','2026-09-21 09:44:32.147',NULL,'::1','node','2026-09-14 09:44:32.148','2026-09-14 09:44:32.148'),('d814f5b9-970a-45a4-a0b3-e4166da4d58e','e1bc0053-cb39-4c99-a767-7ea0e525bb09','39e930391d10a77bd623774093851cd2cbfbd272325febb14c1a77c8b4542241','2026-09-21 09:32:08.352',NULL,'::1','node','2026-09-14 09:32:08.359','2026-09-14 09:32:08.359'),('d8dbe099-f7f3-447c-9a33-0a775d5879c2','53f1c752-81fb-41ca-98b5-c918cd4f1f13','2093638977d41c2a6a06b8037e6754955faefa3fa11c29994356a6aba55d7ae5','2026-09-21 09:39:12.127',NULL,'::1','node','2026-09-14 09:39:12.134','2026-09-14 09:39:12.134'),('dc8c385e-3f73-43ec-9049-c6a1b5956e72','7d7672f8-ccf5-4f41-a1b9-9ec4a6691bfc','05f0b2ad613025547a694b67c1025f285aa796df4a5bdb0c3bb53f7eca827b01','2026-09-21 09:32:13.015',NULL,'::1','node','2026-09-14 09:32:13.022','2026-09-14 09:32:13.022'),('dd791f23-525f-41c6-b4a7-ff7be827c9b9','d5237dfa-2f64-4af2-b922-f66f0b1c06e8','fb7ce0fb538258778b35fd0ac4024e9741734d14b99e684252bf32ffe1adc37e','2026-09-21 09:22:01.657',NULL,'::1',NULL,'2026-09-14 09:22:01.662','2026-09-14 09:22:01.662'),('dec941ad-7d1c-4c6d-afba-cdf8a43687b0','26bb02d1-9287-4323-b73d-ee98f57cd9ad','ecb1413d681c0956ec7220674dd92a16ac6a9a3a454f1e87a6e5e6d491d87617','2026-09-20 17:28:43.477',NULL,'::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-13 17:28:43.489','2026-09-13 17:28:43.489'),('e0febb07-c236-4f72-8e01-2d8a903c2732','3e2e9bcc-c602-453a-a41f-5c1a5a86c1dd','c4335e091d5e44a821e6d96de950d7c63e68c5cff8991d96403822b34e3a59f6','2026-09-21 09:32:35.117',NULL,'::1','node','2026-09-14 09:32:35.124','2026-09-14 09:32:35.124'),('e125a300-3d4e-4201-b351-9404512b71aa','5241a2f5-e444-4567-97e1-82732100473f','bb974e788c95e52bf7b5396db35e436f395ef4817e841553ad565c67efc23945','2026-09-21 09:31:54.949',NULL,'::1','node','2026-09-14 09:31:54.956','2026-09-14 09:31:54.956'),('e7429a04-bfdd-4b42-bf3c-ad133a3218af','143d7cb7-697b-4907-8ea4-26d5555af4f3','8c4061e0c23a33be1d28f3356b78c14bcd0d4507673330c116a778989c8b924d','2026-09-21 09:44:10.400',NULL,'::1','node','2026-09-14 09:44:10.402','2026-09-14 09:44:10.402'),('e7e482a4-dcde-44a2-bd97-f6826344a759','69d241a0-9a20-4ab7-a5e9-a08de3cd4d8d','01bfe35af6f0cc5bf2664968ce023bfa30ac153ee885e14a80d00997b502ccaa','2026-09-21 09:43:28.562',NULL,'::1','node','2026-09-14 09:43:28.565','2026-09-14 09:43:28.565'),('e91707d9-7c25-441a-8406-9f7412158e0c','42031727-182d-4e06-ae20-f4de3f6fe498','dad2596ce55ce3ab604dd6d7450712fbc90ecb635bfa5c2a3aa57295bcf22e1d','2026-09-21 09:32:55.858',NULL,'::1','node','2026-09-14 09:32:55.865','2026-09-14 09:32:55.865'),('ebe1b373-fd35-4f8c-8fb3-08698dd920ba','b514f269-8dfa-400c-9d45-75754d0700f6','c641489adee7f739616db1a936d4579a30c453521d3d596790e4d57770753646','2026-09-21 09:50:14.137',NULL,'::1','node','2026-09-14 09:50:14.140','2026-09-14 09:50:14.140'),('ef1a4125-5012-4cee-8b7e-974eec62e9e9','26bb02d1-9287-4323-b73d-ee98f57cd9ad','c257d33dc357c90b116d328594b40d1a31beca0189200b0199edb82a0a4a1ffc','2026-09-21 10:09:24.887','2026-09-14 10:14:46.410',NULL,NULL,'2026-09-14 10:09:24.894','2026-09-14 10:14:46.413'),('f523aaec-ba57-4511-b939-9ecc43b0dc80','27d44630-7fdd-4782-8285-88443456d435','5d9d621818a9a6f6624d12e40cd2bd8d78b4c77eae8e33f2f0b750c3c5cefc35','2026-09-21 09:44:32.522',NULL,'::1','node','2026-09-14 09:44:32.524','2026-09-14 09:44:32.524'),('f67b6ad2-5fdc-4888-a332-1bf55936ec21','26bb02d1-9287-4323-b73d-ee98f57cd9ad','6b0626b4131c199a5bd35978994329e64dffd16c94d2a597a8ff876d5bc56f14','2026-09-20 18:10:27.645','2026-09-13 18:26:32.668','::1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Safari/537.36','2026-09-13 18:10:27.647','2026-09-13 18:26:32.669'),('f7999e86-a18d-40be-9f08-355c9621dff7','7eb1b993-bdad-4a26-ad0b-95f41335f265','0d3ccd1e50a17f92be7c0d83eba40af027ab186a87d4c5055d7991cf035ccbb4','2026-09-21 09:23:26.475','2026-09-14 09:23:26.482',NULL,NULL,'2026-09-14 09:23:26.478','2026-09-14 09:23:26.484'),('f7b5db73-d948-4ea6-bb60-04bf563b1836','fdd798be-44e2-4f08-83be-08cf3e5eb469','67bd3633de843b0755d6559f19f4fbf55ba3a8f0d160f459c2380121ccec4502','2026-09-21 09:44:10.207',NULL,'::1','node','2026-09-14 09:44:10.209','2026-09-14 09:44:10.209'),('f7bcd53c-85bb-4369-b44a-84b01d014d7d','5b3a2a0b-a044-4c7f-a677-91f5db5b40f4','0be2eb3d8a7558a108646ad05a44e47f55cd9f479769ea98201284cdaf6b0f20','2026-09-21 09:43:28.371',NULL,'::1','node','2026-09-14 09:43:28.372','2026-09-14 09:43:28.372'),('f99add17-3192-404c-89b4-729b01ac2fc7','08829402-4dde-42d8-b4b2-a715f47d9ab9','dff32a56b1cfa5921b7b16b2fdf35afbb5b7c2f991cf44fe1bfe3bafb8af1e2a','2026-09-21 09:44:32.047',NULL,'::1','node','2026-09-14 09:44:32.049','2026-09-14 09:44:32.049'),('fc96936b-d724-4126-b8d0-8e25bd6d5fc5','27c468df-5c5a-4bb6-95a1-0bcab8c68802','a38ab8544566cd708f9f16752605f1c63b238c3aacf468b349e31abfbaf8387a','2026-09-21 09:50:14.255',NULL,'::1','node','2026-09-14 09:50:14.257','2026-09-14 09:50:14.257'),('fe25df3f-56c5-4251-bec6-4b8283362f0f','0f23061e-7bf7-4e21-9ce5-c03951127c15','0ccc85f4d05adbfd621188d9e125a7ae37994baca9a38e84361ba8ca36439063','2026-09-21 09:32:34.929',NULL,'::1','node','2026-09-14 09:32:34.936','2026-09-14 09:32:34.936'),('fe854bda-e71d-4c3a-aff8-59d8962280b9','8e1295f5-e07b-4e79-9abc-acb382f09031','6e1411c84558d4b8295fd6c8c0ec5a478b2e24621ec792273ba701fa04c0e5a9','2026-09-21 09:34:50.746',NULL,'::1','node','2026-09-14 09:34:50.749','2026-09-14 09:34:50.749'),('ff55fdd1-49a9-4d01-9a6f-1e735b965fb1','26bb02d1-9287-4323-b73d-ee98f57cd9ad','18a5ebd23647ba656906536208502a06c751b21ae3e784699748e5795ebef2ef','2026-09-21 09:30:07.797',NULL,'::1',NULL,'2026-09-14 09:30:07.817','2026-09-14 09:30:07.817'),('ffccba62-411a-4f31-8801-0d4f82d118df','1a362270-b472-4d9c-b411-ef036aef1d8b','75f71551dd5675450a54134a3374e32220293917d88465001472676155ded723','2026-09-21 09:22:48.192','2026-09-14 09:22:48.540','::1',NULL,'2026-09-14 09:22:48.197','2026-09-14 09:22:48.545');
/*!40000 ALTER TABLE `refresh_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sports`
--

DROP TABLE IF EXISTS `sports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sports` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `icon` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `isTeamSport` tinyint(1) NOT NULL DEFAULT '1',
  `minPlayers` int NOT NULL DEFAULT '1',
  `maxPlayers` int NOT NULL DEFAULT '22',
  `substitutes` int NOT NULL DEFAULT '0',
  `scoringType` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'POINTS',
  `matchFormat` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT 'STANDARD',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sports_name_key` (`name`),
  UNIQUE KEY `sports_slug_key` (`slug`),
  KEY `sports_slug_idx` (`slug`),
  KEY `sports_isActive_idx` (`isActive`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sports`
--

LOCK TABLES `sports` WRITE;
/*!40000 ALTER TABLE `sports` DISABLE KEYS */;
INSERT INTO `sports` VALUES ('3cbe8c72-c8d3-48e7-b36f-30d691ab1906','Football','football','Team sport played with a spherical ball between two teams of 11 players.','soccer-ball',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.146','2026-09-13 17:34:22.006'),('42be231d-8629-45be-8d84-d204ffdb74e5','Table Tennis','table-tennis','Sport in which two or four players hit a lightweight ball back and forth across a table using small rackets.','ping-pong',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.174','2026-09-13 16:21:35.174'),('4cd2fde8-d4cb-456b-86b2-2219ac55ae4e','Cricket','cricket','Bat-and-ball game played between two teams of eleven players.','cricket-ball',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.130','2026-09-13 17:34:21.995'),('76562dfa-07c9-4f8a-9618-0ed731d4cf08','Hockey','hockey','Sport in which two teams play against each other by trying to maneuver a ball or puck into the opponent goal.','hockey-stick',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.183','2026-09-13 16:21:35.183'),('7765f4d9-6186-4857-b1d7-763fab7282d4','Kabaddi','kabaddi','Contact team sport played between two teams of seven players.','kabaddi',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.188','2026-09-13 16:21:35.188'),('ae08afd8-ff20-4f55-8243-ce1420061f8e','Basketball','basketball','Team sport in which two teams score points by throwing a ball through a hoop.','basketball',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.161','2026-09-13 17:34:22.018'),('d5daecb2-5afd-47c2-b9f4-158011779add','Tennis','tennis','Racket sport played individually against a single opponent or between two teams of two players.','tennis-racket',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.137','2026-09-13 17:34:22.002'),('e196e54a-8667-4945-9386-ee2d1558cabb','Volleyball','volleyball','Team sport in which two teams of six players are separated by a net.','volleyball',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.170','2026-09-13 16:21:35.170'),('f348d568-6289-4a61-99cd-9a6c3296415f','Badminton','badminton','Racket sport played using racquets to hit a shuttlecock across a net.','shuttlecock',1,1,1,22,0,'POINTS','STANDARD','2026-09-13 16:21:35.153','2026-09-13 17:34:22.013');
/*!40000 ALTER TABLE `sports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `team_members`
--

DROP TABLE IF EXISTS `team_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `team_members` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `teamId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `playerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('ACTIVE','INACTIVE','REMOVED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `joinedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `team_members_teamId_playerId_key` (`teamId`,`playerId`),
  KEY `team_members_teamId_idx` (`teamId`),
  KEY `team_members_playerId_idx` (`playerId`),
  CONSTRAINT `team_members_playerId_fkey` FOREIGN KEY (`playerId`) REFERENCES `player_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `team_members_teamId_fkey` FOREIGN KEY (`teamId`) REFERENCES `teams` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `team_members`
--

LOCK TABLES `team_members` WRITE;
/*!40000 ALTER TABLE `team_members` DISABLE KEYS */;
INSERT INTO `team_members` VALUES ('2405c68f-4424-4d18-bd9c-b0ae802a8381','0b358bb5-35dd-4f9e-8c79-37fe06acaae6','3b4d565c-2606-49cb-aaf2-6aa75c035b1a','ACTIVE','2026-09-14 09:50:14.602'),('a633bb80-5db7-4e9b-a152-388923bbebf1','622b8a5d-dd18-474a-b2cc-4f90ef31e9e5','5356cc0f-dc26-4725-bbce-c442e8be8d62','ACTIVE','2026-09-14 09:32:56.710'),('aa8ddf20-5340-4aeb-8cee-85b68f6db9c4','622b8a5d-dd18-474a-b2cc-4f90ef31e9e5','e1fd4ce7-bb12-4ef2-bc72-1d79a5b7afc1','ACTIVE','2026-09-14 09:32:56.655');
/*!40000 ALTER TABLE `team_members` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teams`
--

DROP TABLE IF EXISTS `teams`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teams` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `organizerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `logo` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `teams_sportId_idx` (`sportId`),
  KEY `teams_organizerId_idx` (`organizerId`),
  CONSTRAINT `teams_organizerId_fkey` FOREIGN KEY (`organizerId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `teams_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teams`
--

LOCK TABLES `teams` WRITE;
/*!40000 ALTER TABLE `teams` DISABLE KEYS */;
INSERT INTO `teams` VALUES ('0b358bb5-35dd-4f9e-8c79-37fe06acaae6','Delhi Strikers XI 413865','f348d568-6289-4a61-99cd-9a6c3296415f','b514f269-8dfa-400c-9d45-75754d0700f6',NULL,NULL,'Delhi',NULL,NULL,'2026-09-14 09:50:14.571','2026-09-14 09:50:14.571'),('3392a26c-3c9f-4297-963a-8864b8e48f73','Thunderbolts FC 354416','f348d568-6289-4a61-99cd-9a6c3296415f','d81351d3-842f-4290-8106-83534db41450',NULL,NULL,'Mumbai',NULL,NULL,'2026-09-14 09:32:35.707','2026-09-14 09:32:35.707'),('5f25b6c1-c64d-498f-b3f5-62a321780d9c','Delhi Warriors 490535','f348d568-6289-4a61-99cd-9a6c3296415f','8e1295f5-e07b-4e79-9abc-acb382f09031',NULL,NULL,'Delhi',NULL,NULL,'2026-09-14 09:34:51.326','2026-09-14 09:34:51.326'),('622b8a5d-dd18-474a-b2cc-4f90ef31e9e5','Thunderbolts FC 375412','f348d568-6289-4a61-99cd-9a6c3296415f','0e654b0e-9e82-4fee-995d-96c7e03e3c0f',NULL,NULL,'Mumbai',NULL,NULL,'2026-09-14 09:32:56.622','2026-09-14 09:32:56.622');
/*!40000 ALTER TABLE `teams` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tournament_group_teams`
--

DROP TABLE IF EXISTS `tournament_group_teams`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tournament_group_teams` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `groupId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `teamId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tournament_group_teams_groupId_teamId_key` (`groupId`,`teamId`),
  KEY `tournament_group_teams_groupId_idx` (`groupId`),
  KEY `tournament_group_teams_teamId_idx` (`teamId`),
  CONSTRAINT `tournament_group_teams_groupId_fkey` FOREIGN KEY (`groupId`) REFERENCES `tournament_groups` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `tournament_group_teams_teamId_fkey` FOREIGN KEY (`teamId`) REFERENCES `teams` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tournament_group_teams`
--

LOCK TABLES `tournament_group_teams` WRITE;
/*!40000 ALTER TABLE `tournament_group_teams` DISABLE KEYS */;
/*!40000 ALTER TABLE `tournament_group_teams` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tournament_groups`
--

DROP TABLE IF EXISTS `tournament_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tournament_groups` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tournamentId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `displayOrder` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `tournament_groups_tournamentId_name_key` (`tournamentId`,`name`),
  KEY `tournament_groups_tournamentId_idx` (`tournamentId`),
  CONSTRAINT `tournament_groups_tournamentId_fkey` FOREIGN KEY (`tournamentId`) REFERENCES `tournaments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tournament_groups`
--

LOCK TABLES `tournament_groups` WRITE;
/*!40000 ALTER TABLE `tournament_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `tournament_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tournament_registrations`
--

DROP TABLE IF EXISTS `tournament_registrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tournament_registrations` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tournamentId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `teamId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('PENDING','APPROVED','REJECTED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `registeredAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `approvedAt` datetime(3) DEFAULT NULL,
  `rejectedAt` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tournament_registrations_tournamentId_teamId_key` (`tournamentId`,`teamId`),
  KEY `tournament_registrations_tournamentId_idx` (`tournamentId`),
  KEY `tournament_registrations_teamId_idx` (`teamId`),
  KEY `tournament_registrations_status_idx` (`status`),
  CONSTRAINT `tournament_registrations_teamId_fkey` FOREIGN KEY (`teamId`) REFERENCES `teams` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `tournament_registrations_tournamentId_fkey` FOREIGN KEY (`tournamentId`) REFERENCES `tournaments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tournament_registrations`
--

LOCK TABLES `tournament_registrations` WRITE;
/*!40000 ALTER TABLE `tournament_registrations` DISABLE KEYS */;
INSERT INTO `tournament_registrations` VALUES ('db784413-3968-4ed0-8a5b-5d9606d4fc12','f402b6ce-d38c-4188-a222-8e8b3d9ee7b5','5f25b6c1-c64d-498f-b3f5-62a321780d9c','PENDING','2026-09-14 09:34:51.348',NULL,NULL);
/*!40000 ALTER TABLE `tournament_registrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tournaments`
--

DROP TABLE IF EXISTS `tournaments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tournaments` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `sportId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `organizerId` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `location` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `startDate` datetime(3) NOT NULL,
  `endDate` datetime(3) NOT NULL,
  `registrationStart` datetime(3) DEFAULT NULL,
  `registrationEnd` datetime(3) DEFAULT NULL,
  `maxTeams` int NOT NULL DEFAULT '16',
  `entryFee` double NOT NULL DEFAULT '0',
  `format` enum('LEAGUE','ROUND_ROBIN','GROUP_STAGE','KNOCKOUT','GROUP_AND_KNOCKOUT') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'LEAGUE',
  `status` enum('DRAFT','REGISTRATION_OPEN','REGISTRATION_CLOSED','FIXTURES_GENERATED','ONGOING','COMPLETED','CANCELLED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DRAFT',
  `logo` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `winnerTeamId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `runnerUpTeamId` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `completedAt` datetime(3) DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tournaments_slug_key` (`slug`),
  KEY `tournaments_sportId_idx` (`sportId`),
  KEY `tournaments_organizerId_idx` (`organizerId`),
  KEY `tournaments_status_idx` (`status`),
  KEY `tournaments_startDate_idx` (`startDate`),
  CONSTRAINT `tournaments_organizerId_fkey` FOREIGN KEY (`organizerId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `tournaments_sportId_fkey` FOREIGN KEY (`sportId`) REFERENCES `sports` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tournaments`
--

LOCK TABLES `tournaments` WRITE;
/*!40000 ALTER TABLE `tournaments` DISABLE KEYS */;
INSERT INTO `tournaments` VALUES ('f402b6ce-d38c-4188-a222-8e8b3d9ee7b5','Delhi Super League 490535','delhi-super-league-490535','Top tier city tournament','f348d568-6289-4a61-99cd-9a6c3296415f','8e1295f5-e07b-4e79-9abc-acb382f09031','National Stadium','Delhi','Delhi',NULL,'2026-09-15 09:34:51.266','2026-09-16 09:34:51.266','2026-09-14 09:34:51.266','2026-09-14 21:34:51.266',8,500,'LEAGUE','REGISTRATION_OPEN',NULL,NULL,NULL,NULL,'2026-09-14 09:34:51.278','2026-09-14 09:34:51.278');
/*!40000 ALTER TABLE `tournaments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mobile` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `passwordHash` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('PLAYER','ORGANIZER','COACH','ADMIN') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PLAYER',
  `isActive` tinyint(1) NOT NULL DEFAULT '1',
  `isVerified` tinyint(1) NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_key` (`email`),
  UNIQUE KEY `users_mobile_key` (`mobile`),
  KEY `users_email_idx` (`email`),
  KEY `users_mobile_idx` (`mobile`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES ('03dce011-d6ac-452e-9204-8d7dfa96f36d','Test Player 1','p1_341676@example.com','9200341676','$2a$10$pki5FUyjyyfHT9CutObFfu7k3ktU/GbDDunFSn87T77Lex49pxPOa','PLAYER',1,0,'2026-09-14 09:32:22.123','2026-09-14 09:32:22.123'),('08829402-4dde-42d8-b4b2-a715f47d9ab9','Academy Owner','org_acad_071865@example.com','6100071865','$2a$10$XbXog3rLByZ1jz.D/Xq0TuExcuyASWfNJ753bpjfSswb/WTFqBWZq','ORGANIZER',1,0,'2026-09-14 09:44:32.039','2026-09-14 09:44:32.039'),('0e654b0e-9e82-4fee-995d-96c7e03e3c0f','Test Organizer','org_375412@example.com','9100375412','$2a$10$N0wWoZMED.t5yUdB5yH5Oe8PZEPxXr0bGFkY4NscNbofrvfDIc9rS','ORGANIZER',1,0,'2026-09-14 09:32:55.656','2026-09-14 09:32:55.656'),('0ec8ca92-b380-4891-b55f-e14d054e9410','Organizer Two','org2_mt_490535@example.com','8200490535','$2a$10$2yMIJikCmTWF7SB36a.2puzBp43febrL6it6xwAEa2dhUm7lusC2C','ORGANIZER',1,0,'2026-09-14 09:34:50.843','2026-09-14 09:34:50.843'),('0f23061e-7bf7-4e21-9ce5-c03951127c15','Test Player 1','p1_354416@example.com','9200354416','$2a$10$zzwilcnLCts17vzQZ6ySrelcW/m2CY9raSNeoL9lIh0fUo4DC6mSO','PLAYER',1,0,'2026-09-14 09:32:34.918','2026-09-14 09:32:34.918'),('13d7b322-8e9d-4138-a6f4-631a23003301','Test Organizer','org_296367@example.com','9100296367','$2a$10$oLX8ssDaVHfDNfOCjrOWE.wT1mC4qG7L8X2lo0501LKXXtJoPozui','ORGANIZER',1,0,'2026-09-14 09:31:36.608','2026-09-14 09:31:36.608'),('143d7cb7-697b-4907-8ea4-26d5555af4f3','Academy Owner','org_acad_049880@example.com','6100049880','$2a$10$s7syopAQ1np8IU9aiUeGDest8NHcAHEn48fgXrATYcwzsDERd2Hwe','ORGANIZER',1,0,'2026-09-14 09:44:10.080','2026-09-14 09:44:10.080'),('15854738-015d-4982-87a7-b685b8dffc81','Test Player 2','p2_375412@example.com','9300375412','$2a$10$fNeX.4rGhhkRQqWgNpE5He/QwcvLy5V.8a6uTUJSWwJfX/..Clpse','PLAYER',1,0,'2026-09-14 09:32:56.038','2026-09-14 09:32:56.038'),('18257e1c-e21d-46d0-85bd-7c698e83e80a','Player Student','player_acad_008041@example.com','6300008041','$2a$10$2jONVwGcEqnpqKlKhukTJey/FsqIybUs72JL7niXy42bmEOQcWbES','PLAYER',1,0,'2026-09-14 09:43:28.461','2026-09-14 09:43:28.461'),('1a362270-b472-4d9c-b411-ef036aef1d8b','Auth Test Player','auth_test_1789377768023@playxera.com','9777768023','$2a$10$YrE/iqP6zj/uw6VIlW0.HuNg07Or8ynvmK/ae0I6g7f8KBTfj.PD6','PLAYER',1,0,'2026-09-14 09:22:48.181','2026-09-14 09:22:48.181'),('1af37faf-0cca-4987-9676-0a98f8bcb781','Test Flutter Player','player_1789323589492@playxera.com','9823589492','$2a$10$2gWX6moqcHzMyVZIqVraK.NcvCq.1BQI.xh4jF0rMDh1R9aUqV2K6','PLAYER',1,0,'2026-09-13 18:19:49.563','2026-09-13 18:19:49.563'),('26bb02d1-9287-4323-b73d-ee98f57cd9ad','System Admin','admin@playxera.com','9999999999','$2a$10$euWVfm37WLxQDvHqop.KJen2vJEce5qgmD5GgC/rPUV/7ZDUQ/yN2','ADMIN',1,1,'2026-09-13 16:12:36.630','2026-09-14 10:13:53.138'),('27c468df-5c5a-4bb6-95a1-0bcab8c68802','Notifications Player','player_notif_413865@example.com','6500413865','$2a$10$RNt7nbT2cqwPl2yNB28qBORBbJGmaQLTOrNCIYcqyWO46IhDHW6n6','PLAYER',1,0,'2026-09-14 09:50:14.243','2026-09-14 09:50:14.243'),('27d44630-7fdd-4782-8285-88443456d435','Player Student','player_acad_071865@example.com','6300071865','$2a$10$kf7kGnBDNqVTQZU3/oLylezQ1hq/i8DWSLsPJ/6h8LonAbjH6sygi','PLAYER',1,0,'2026-09-14 09:44:32.237','2026-09-14 09:44:32.237'),('339eb721-9258-444e-99a5-d46189eae4ce','Auth Test Player','auth_test_1789377792076@playxera.com','9777792076','$2a$10$7vaOPzu6Ar39DbDWa23lsO3jCInAU8ufk8yrdBhFS3kyNJz.tnUG.','PLAYER',1,0,'2026-09-14 09:23:12.180','2026-09-14 09:23:12.180'),('3e2e9bcc-c602-453a-a41f-5c1a5a86c1dd','Test Player 2','p2_354416@example.com','9300354416','$2a$10$dG9lmNs3ELMz6JZxirwzN.dqs00Xi/rWnj4iUPflPf4gzSceV5FnW','PLAYER',1,0,'2026-09-14 09:32:35.109','2026-09-14 09:32:35.109'),('42031727-182d-4e06-ae20-f4de3f6fe498','Test Player 1','p1_375412@example.com','9200375412','$2a$10$D5k33.TOv9028cWBCZL6nuhCWMFAnA7P5oH8yl8X9Cm63pUfbvEzu','PLAYER',1,0,'2026-09-14 09:32:55.851','2026-09-14 09:32:55.851'),('4cbadff7-9026-42cb-92cb-aa7cc5058832','Test Organizer','org_327367@example.com','9100327367','$2a$10$GfPW1Gn.zu/78u9JCstwl.Uv7xX0zHMilF5iB5KCVnkKsALI2AqZ.','ORGANIZER',1,0,'2026-09-14 09:32:07.599','2026-09-14 09:32:07.599'),('4ed3ed8f-0d27-424a-9ed8-bb74a969dfe4','Player One','player1_mt_490535@example.com','8300490535','$2a$10$QPdmWFlC1FPFIuGNSZoCz.XgBVFV3nbLgxBD5.YzVtRCbF2MswpEi','PLAYER',1,0,'2026-09-14 09:34:50.940','2026-09-14 09:34:50.940'),('5241a2f5-e444-4567-97e1-82732100473f','Test Player 1','p1_314489@example.com','9200314489','$2a$10$mKtA9jkIdyZdrBPnEiLgZOP0IWWXNHXiiZ/oUOEPfeZMT7McSBSJi','PLAYER',1,0,'2026-09-14 09:31:54.940','2026-09-14 09:31:54.940'),('53f1c752-81fb-41ca-98b5-c918cd4f1f13','Ground Admin','admin_grd_751597@example.com','7100751597','$2a$10$Q56DcztOxat4nlG8Ny7ZleITZvnqJnPrnhOQuf0oMBufqEhq7CJii','ORGANIZER',1,0,'2026-09-14 09:39:11.782','2026-09-14 09:39:11.782'),('577fb029-bce6-4ad2-998a-a680c371da71','Player Student','player_acad_049880@example.com','6300049880','$2a$10$tAcABPxaCVnHa6Kggc5KauxxV9VOC7uC7K9ayFHlgXGysvVopHxOi','PLAYER',1,0,'2026-09-14 09:44:10.299','2026-09-14 09:44:10.299'),('5b3a2a0b-a044-4c7f-a677-91f5db5b40f4','Coach Test','coach_acad_008041@example.com','6200008041','$2a$10$QqsEhlV1QtTim5CN41HvxuponJ7po9uEqlSbsPaVsZl2p0zTEGG6K','COACH',1,0,'2026-09-14 09:43:28.362','2026-09-14 09:43:28.362'),('69d241a0-9a20-4ab7-a5e9-a08de3cd4d8d','Academy Owner','org_acad_008041@example.com','6100008041','$2a$10$KcapkB6BLG5ZzfeEYnUWKemh8adrxsyowNWcxlNydAckTzP7wse1e','ORGANIZER',1,0,'2026-09-14 09:43:28.239','2026-09-14 09:43:28.239'),('7d6a4ead-b5c4-467a-9510-66a4cf837052','Player One','u1_grd_751597@example.com','7200751597','$2a$10$A9RAE5MBxgjsCZnjaEhFluXxkT/EdmLyIW01W0w4WrM6hBgBryjhm','PLAYER',1,0,'2026-09-14 09:39:11.927','2026-09-14 09:39:11.927'),('7d7672f8-ccf5-4f41-a1b9-9ec4a6691bfc','Test Organizer','org_332601@example.com','9100332601','$2a$10$5eYVfCA4muuOzA2HIZM.x.QN5atWlzLcbgNzYkR6QdWtExAbhRmdm','ORGANIZER',1,0,'2026-09-14 09:32:12.816','2026-09-14 09:32:12.816'),('7eb1b993-bdad-4a26-ad0b-95f41335f265','Auth Test Player','auth_test_1789377806099@playxera.com','9777806099','$2a$10$zQEHilSGBiL5DTkKWBU80uEwQtxjVcdIWDGqEBF.Q/QjmP7i9zTb.','PLAYER',1,0,'2026-09-14 09:23:26.238','2026-09-14 09:23:26.238'),('8185f6b4-ceee-49da-9977-07f921ae9fd5','Achievement Test Player','ach_player_1789378218082@playxera.com','9578218082','$2a$10$dn6TMhKdgVcOg/ha0WHceuzjuJbl3vJCV4D4Yf0J1o9v3Ix92NQHK','PLAYER',1,0,'2026-09-14 09:30:18.263','2026-09-14 09:30:18.263'),('8e074cc4-a0ce-459d-8833-954137eac945','Test Player 1','p1_296367@example.com','9200296367','$2a$10$kkkKifTv0lQU6Ol3Lne46ufs068o30BFfNU3zALnQ0z3iG.KDzM1W','PLAYER',1,0,'2026-09-14 09:31:36.825','2026-09-14 09:31:36.825'),('8e1295f5-e07b-4e79-9abc-acb382f09031','Organizer One','org1_mt_490535@example.com','8100490535','$2a$10$E15VpZzDh83gq.GFO8gZe.H7mbi6VoCy.vxj3njeZESHxJaC6EFm6','ORGANIZER',1,0,'2026-09-14 09:34:50.729','2026-09-14 09:34:50.729'),('988f6aa8-bc13-48cd-a73e-063c5869e154','Test Player 2','p2_327367@example.com','9300327367','$2a$10$W0DIj3femqniIZsIeBpUQegVwojcES8p0na17AckhcToXzyoz4PvC','PLAYER',1,0,'2026-09-14 09:32:07.979','2026-09-14 09:32:07.979'),('a088f6ba-62f0-4ad7-866b-21600e74dc05','Test Player 2','p2_341676@example.com','9300341676','$2a$10$HcRE0NfRo2JhppvtDaG0suH41tlFk8UEqrH8AQkhF3.UBsM/VAPNy','PLAYER',1,0,'2026-09-14 09:32:22.312','2026-09-14 09:32:22.312'),('a7a77b6e-3503-483e-a7a3-ad4bca320d84','Coach Test','coach_acad_071865@example.com','6200071865','$2a$10$dZ.K7lMpBP1OJ.ydAF2keexxQm/LAB0OxLikXI3YD85hvvBWSD80u','COACH',1,0,'2026-09-14 09:44:32.140','2026-09-14 09:44:32.140'),('ad66d5f9-e859-46ff-9bf0-32798a88365c','Security Test Player','sec_player_1789378052428@playxera.com','9678052428','$2a$10$jtv1hXsOzDW4nZZaSX9wA.zTeHr.Ubjs37keFfDzQ2AXtk8zmKxxW','PLAYER',1,0,'2026-09-14 09:27:32.527','2026-09-14 09:27:32.604'),('adc1c2ba-898d-48d7-91da-847c67af8213','Test Organizer','org_314489@example.com','9100314489','$2a$10$BgqWCYOcYE0z/PVr0vTAu.XL8NHZk6mA./mRGh2HXL6Qiq.k3ACyK','ORGANIZER',1,0,'2026-09-14 09:31:54.731','2026-09-14 09:31:54.731'),('b218574a-14cf-4b0e-94d3-82b28b3e36ec','Test Flutter Player','player_1789324154459@playxera.com','9824154459','$2a$10$CS6UTRkmrvskbWAIg3fR..vfdplu7mbJvO9omsf5UXXONA3Ag7wAm','PLAYER',1,0,'2026-09-13 18:29:14.593','2026-09-13 18:29:14.593'),('b514f269-8dfa-400c-9d45-75754d0700f6','Notifications Organizer','org_notif_413865@example.com','6400413865','$2a$10$06SpfrVX1woj2NNY6SBfN.W9nrccEz/Ao2h3ncEy4ov10Guq06gRO','ORGANIZER',1,0,'2026-09-14 09:50:14.114','2026-09-14 09:50:14.114'),('b763c02f-80b8-45c2-b25d-50c971f44016','Player Two','u2_grd_751597@example.com','7300751597','$2a$10$/1TpmVksdJ1VfdGfDJ1NzOusIjSx05kb9mCsU0byrckrialnanrxC','PLAYER',1,0,'2026-09-14 09:39:12.035','2026-09-14 09:39:12.035'),('bdf46f77-ca86-4f0f-be34-92a3b77cf6ec','Test Player 2','p2_314489@example.com','9300314489','$2a$10$hXRCvq5REg/nB9XJxTFTy.ZtAq7wGmQaxadMmNWd6/Yotat/tTmoa','PLAYER',1,0,'2026-09-14 09:31:55.130','2026-09-14 09:31:55.130'),('ce9b4afc-05b6-4591-b170-a19d3dc7d706','Test Organizer','org_341676@example.com','9100341676','$2a$10$7unO8ThLz9uZcjgzCoWGS.kIjsgQk/JYoOKTBAUYP1OnhzqDWv0yW','ORGANIZER',1,0,'2026-09-14 09:32:21.917','2026-09-14 09:32:21.917'),('d5237dfa-2f64-4af2-b922-f66f0b1c06e8','Auth Test Player','auth_test_1789377720989@playxera.com','9777720989','$2a$10$KhHdXsuDXcPxpYlqhinzYe1liKBL1TkA73yXJHvrzw4HFpX8LXK12','PLAYER',1,0,'2026-09-14 09:22:01.613','2026-09-14 09:22:01.613'),('d81351d3-842f-4290-8106-83534db41450','Test Organizer','org_354416@example.com','9100354416','$2a$10$5mWtTGWpIw8rDBUxiGFPjOvQEvtwcVM4htUBiwDBwsUOqW33gsjbS','ORGANIZER',1,0,'2026-09-14 09:32:34.707','2026-09-14 09:32:34.707'),('e1bc0053-cb39-4c99-a767-7ea0e525bb09','Test Player 1','p1_327367@example.com','9200327367','$2a$10$P8gav8iHy3wSzBuUDDggB.UsW699KVxpAPCDBo2CaCiuhctsUFYyW','PLAYER',1,0,'2026-09-14 09:32:07.790','2026-09-14 09:32:07.790'),('e8ebe8a8-5255-4c0b-985f-bb82bb945d89','Test Player 2','p2_296367@example.com','9300296367','$2a$10$j3FGQUgduFdQ33/dLbCmU.vV7yQG3C/OV3/5iliYF0BLq8naQqJ4i','PLAYER',1,0,'2026-09-14 09:31:37.017','2026-09-14 09:31:37.017'),('faa51f89-6dfa-4ba6-840f-6f7eca84a5d4','Achievement Test Player','ach_player_1789378207826@playxera.com','9578207826','$2a$10$hrs8Z8LPeIgu62E5iM6.mum9cUmHgprVSfuJCGvniANtwfGFGhFF6','PLAYER',1,0,'2026-09-14 09:30:08.004','2026-09-14 09:30:08.004'),('fdd798be-44e2-4f08-83be-08cf3e5eb469','Coach Test','coach_acad_049880@example.com','6200049880','$2a$10$yI2.lXva8tk3GvdFMen1kuojz0S5XMCVlRa3jQgoHWXW1rg.JrQWC','COACH',1,0,'2026-09-14 09:44:10.198','2026-09-14 09:44:10.198');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'playxera_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-09-14 15:54:39
