# Playxera Online Sports Platform — Initial Repository Audit Report

**Audit Timestamp:** 2026-03-31  
**Initial Commit SHA:** `3745e15529e9ab1e53e4b59d16d8ad9544020e59`  
**Git Branch:** `fix/production-readiness`  
**Target Environment:** Production Readiness, Security, Functionality & UI/UX Hardening  

---

## Executive Audit Summary

A comprehensive repository-wide audit was conducted across the Flutter mobile client, NestJS backend API, Prisma ORM schema, and MySQL database. The application exhibits strong foundational domain architecture across sports booking, academies, tournaments, marketplace, and wallet management, but contains obsolete AI modules, financial security risks, and legacy mock fallback dependencies that must be systematically remediated.

---

## Identified Issues & Audit Matrix

| Issue ID | Severity | Affected Module | File & Reference | Root Cause & User Impact | Proposed Correction | Implementation Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **AUD-001** | CRITICAL | AI Removal | `lib/features/ai_assistant/` & `backend/src/ai/` | Deprecated AI Assistant features, sparkle buttons, and mock LLM integrations remain registered in routes and modules. | Completely remove AI Assistant feature module, endpoints, routes, and dependencies; replace with Real Universal Search. | PENDING (Phase 1) |
| **AUD-002** | CRITICAL | AI Removal | `lib/features/video_analysis/` | Deprecated AI video pose detection features and mock video processing pipelines remain in codebase. | Remove AI video analysis modules, routes, and mock pose estimators while preserving legitimate match recording playback. | PENDING (Phase 1) |
| **AUD-003** | HIGH | Search Engine | `lib/core/widgets/smart_search_bar.dart` | Search bar contains AI sparkle buttons and AI voice triggers. | Redesign into a Real Universal Search bar querying sports, venues, academies, coaches, matches, tournaments, and marketplace products. | PENDING (Phase 1) |
| **AUD-004** | CRITICAL | Wallet / Security | `lib/features/payments/` & `backend/src/wallet/` | Payment calculations and wallet top-ups rely on client-provided metadata without mandatory idempotency keys in all paths. | Enforce server-authoritative calculations, integer paise precision, atomic Prisma transactions, and database-backed idempotency constraints. | PENDING (Phase 2) |
| **AUD-005** | HIGH | Security / Auth | `lib/core/network/interceptors/auth_interceptor.dart` | Token refresh interceptor clears secure session on temporary connection timeouts. | Invalidate session only upon conclusive 401 response; implement single-flight refresh and retry locks. | PENDING (Phase 3) |
| **AUD-006** | CRITICAL | Booking Engine | `backend/src/grounds/grounds.service.ts` | Overlapping ground bookings during concurrent checkout checkout windows can create double-booking collisions. | Implement pessimistic slot reservation locking with atomic state transitions and reservation expiration timers. | PENDING (Phase 4) |
| **AUD-007** | HIGH | Marketplace | `backend/src/marketplace/marketplace.service.ts` | Order status updates allow modification of entire orders without restricting seller scope to their owned items. | Enforce item-level seller ownership guards and isolate multi-seller fulfillment items. | PENDING (Phase 5) |
| **AUD-008** | HIGH | Database | `backend/prisma/schema.prisma` | High-frequency query endpoints lack compound indexes, leading to full table scans at scale. | Apply composite indexes (`@@index([userId, status, createdAt])`, `@@index([venueId, bookingDate, status])`). | IN PROGRESS (Phase 10) |

---

## Initial Static Analysis & Test Results
- **Flutter Unit Tests:** `flutter test test/app/config/env_config_test.dart` — PASS (`00:03 +2`)
- **Backend Schema:** Prisma schema validated cleanly.
