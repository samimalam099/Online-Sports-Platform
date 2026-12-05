# Playxera Online Sports Platform — Final Stabilization Baseline & Cross-Module Dependency Audit

**Audit Date:** 2026-12-05  
**Baseline Commit SHA:** `ca6e394532a0ec7122a814b666fa305405079278` (`main`)  
**Working Branch:** `fix/final-production-stabilization`  
**Local MySQL Availability:** `MySQL80` running on `127.0.0.1:3306` (isolated test database `playxera_test` available for Phase 17).

---

## 1. Cross-Module Workflow & Contract Matrix

| # | Workflow | Flutter Screen / Entry | Provider / Repo | API Endpoint | Backend Controller / Service | DB Models | Identified Contract Conflicts / Defects |
| :- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | **Ground Reservation & Wallet Payment** | `GroundBookingSummaryPage` | `walletActionsProvider`, `groundBookingRepositoryProvider` | `POST /grounds/:id/reserve`, `POST /wallet/pay`, `POST /grounds/:id/book` | `GroundsController` / `GroundsService`, `WalletController` / `WalletService` | `GroundBookingReservation`, `Booking`, `Wallet`, `WalletTransaction` | **FIN-01 (P0):** `wallet.service.ts` sets `GroundBookingReservation.status = 'CONFIRMED'`, while `grounds.service.ts:verifyGroundBookingReservation()` requires `status === 'HELD'` and `refundFailedGroundBooking()` only claims `['HELD', 'REFUND_PENDING']`. Wallet payment invalidates the reservation and blocks automatic refund! **FIN-02 (P0):** `idempotencyKey` is optional; different keys can pay the same target twice if target claim is not atomic. |
| **2** | **Ground Reservation & Razorpay Payment** | `GroundBookingSummaryPage`, `TopUpAndPaySheet` | `RazorpayWalletTopUp`, `walletActionsProvider` | `POST /wallet/topup/initiate`, `POST /wallet/topup/verify`, `POST /wallet/pay`, `POST /grounds/:id/book` | `WalletController` / `WalletService`, `GroundsController` / `GroundsService` | `TopupOrder`, `Wallet`, `WalletTransaction`, `GroundBookingReservation`, `Booking` | **FIN-01 / FIN-02:** Same reservation state conflict after `payFromWallet`; `TopupOrder` + `payFromWallet` need deterministic idempotency keys bound to user + operation + reference. |
| **3** | **Tournament Registration & Payment** | `TournamentRegistrationPage`, `TournamentRegistrationSummaryPage` | `walletActionsProvider`, `tournamentProvider` | `POST /tournaments/:id/register`, `POST /tournaments/:id/register-captain-team`, `POST /wallet/pay` | `TournamentsController`, `TournamentRegistrationService`, `WalletService` | `Tournament`, `Team`, `TournamentRegistration`, `WalletTransaction` | **FIN-03 (P0):** `wallet.service.ts` only checks `reg.team.organizerId`; individual/teamless registrations or captain/tournament eligibility/deadline/capacity checks are incomplete in `payFromWallet`. |
| **4** | **Academy Membership & Payment** | `JoinAcademyPage`, `MembershipCheckoutPage` | `academyProviders`, `walletActionsProvider` | `POST /academies/:id/join` | `AcademiesController` / `AcademyMembershipService` | `Academy`, `AcademyMembership`, `AcademyBatch` | **FIN-05:** `PayFromWalletDto` advertises `ACADEMY_ENROLLMENT` in `@IsIn(...)`, but `wallet.service.ts` rejects it as unsupported. |
| **5** | **Coach Booking & Payment** | `CoachProfilePage`, `BookCoachPage` | `coachProviders`, `walletActionsProvider` | `POST /coaches/:id/book` | `CoachesController` / `CoachesService` | `CoachProfile`, `CoachBooking`, `CoachPricingPlan` | **FIN-05:** `PayFromWalletDto` advertises `COACH_BOOKING` in `@IsIn(...)`, but `wallet.service.ts` rejects it as unsupported. |
| **6** | **Marketplace Checkout & Inventory** | `CartPage`, `Marketplace CheckoutPage` | `cartNotifierProvider`, `marketplaceProviders` | `POST /marketplace/checkout/calculate`, `POST /marketplace/orders`, `PATCH /marketplace/seller/:sellerId/orders/:orderId/status` | `MarketplaceController` / `MarketplaceService` | `Product`, `CartItem`, `Order`, `OrderItem`, `UserAddress` | **MKT-01 (P1):** `updateSellerOrderStatus` checks `order.items.some(...)` and mutates the entire shared `Order.status` across all sellers. |
| **7** | **Marketplace Cancellation & Refunds** | `OrderDetailPage`, `ReturnRequestPage` | `marketplaceProviders` | `POST /marketplace/orders/:id/cancel` | `MarketplaceController` / `MarketplaceService` | `Order`, `OrderItem`, `Product`, `Wallet`, `WalletTransaction` | **MKT-02 (P1):** `cancelOrder` prioritizes `walletAmountApplied > 0` without refunding the remaining Razorpay/gateway portion on mixed-payment orders; variant JSON stock updates need atomic locking. |
| **8** | **Partner Earnings & Withdrawals** | `WalletPage`, `WalletWithdrawSheet`, `PartnerEarningsPage` | `walletActionsProvider`, `userWithdrawalsProvider` | `POST /wallet/withdraw`, `POST /wallet/webhook/razorpayx` | `WalletController` / `WalletService` | `Wallet`, `WalletTransaction`, `WithdrawalRequest`, `BankAccount` | **FIN-04 (P1):** `debitPartnerCancellationRefund` decrements `wallet.balance` without checking balance or recording structured partner liability, allowing unintended negative partner balances. **FIN-07 (P1):** Authoritative balances still stored as `Float` in Prisma alongside `amountPaise`. |
| **9** | **Authentication & Refresh Sessions** | `LoginPage`, `SignUpPage`, `OtpPage` | `authNotifierProvider`, `AuthInterceptor` | `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout`, `POST /auth/logout-all` | `AuthController` / `AuthService`, `JwtStrategy` | `User`, `RefreshSession` | **AUTH-01 (P1):** `JwtStrategy.validate` does not verify a server-side session ID (`sid`), so revoked sessions' access tokens remain valid until 15m expiry; `refreshTokens` revocation & replacement creation are not wrapped in a single `$transaction`. |
| **10** | **Customer & Partner Navigation** | `GoRouter` (`routerProvider`) | `authNotifierProvider`, `currentUserProvider` | N/A (Client Routing) | N/A | N/A | **NAV-01 (P0):** `app_router.dart` uses `loc.startsWith('/coach/')` and `loc.startsWith('/academy/')`, blocking players from `/coach/...` or `/academy/...` routes if any customer route shares those prefixes; routes need an explicit policy map. |

---

## 2. State-Transition Contract: Ground Reservation & Payment (FIN-01 Target)

To eliminate the conflict between `WalletService` and `GroundsService`:
1. `GroundsService.createReservation()` creates `GroundBookingReservation` with `status = 'HELD'`, `expiresAt = now + 5m`, `totalAmountPaise`.
2. `WalletService.payFromWallet()` (when `referenceType` is `GROUND_BOOKING` or `GROUND_RESERVATION`):
   - Atomically claims `GroundBookingReservation` using `updateMany({ where: { id, userId, status: 'HELD', expiresAt: { gt: now } }, data: { status: 'PAID_PENDING_CONFIRMATION' } })`.
   - Deducts wallet balance atomically and creates `WalletTransaction` (`SUCCESS`).
3. `GroundsService.createBooking()` (and `verifyGroundBookingReservation()`):
   - Accepts `status` in `['HELD', 'PAID_PENDING_CONFIRMATION']` (allowing `PAID_PENDING_CONFIRMATION` even if `expiresAt` elapsed right after payment, as long as slots remain free!).
   - Creates `Booking` (`CONFIRMED`) and transitions `GroundBookingReservation.status` -> `'CONSUMED'`.
   - If `createBooking()` fails after payment was verified, `refundFailedGroundBooking()` atomically claims `status IN ['HELD', 'PAID_PENDING_CONFIRMATION', 'REFUND_PENDING']` -> `'REFUND_PENDING'` -> calls `walletService.processRefundToWallet()` -> transitions to `'REFUNDED'`.

---

*Proceeding immediately to Phase 1 implementation.*
