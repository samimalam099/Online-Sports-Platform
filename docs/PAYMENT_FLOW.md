# Playxera Payment & Wallet Architectural Flow

---

## 1. Wallet Top-Up Architecture

```
[Flutter Client] 
   │
   ├── 1. POST /api/v1/wallet/topup/initiate
   │      (Amount, IdempotencyKey)
   │
   ▼
[NestJS Backend (wallet.service.ts)]
   │
   ├── 2. Create TopupOrder (PENDING status)
   ├── 3. Create Gateway Order (Razorpay REST API)
   │
   ▼
[Razorpay Native SDK]
   │
   ├── 4. User completes payment via UPI / Card
   │
   ▼
[NestJS Webhook / Verification Endpoint]
   │
   ├── 5. Verify HMAC Signature
   ├── 6. Atomic Transaction:
   │      a. Update TopupOrder (SUCCESS)
   │      b. Credit Wallet Balance (Paise)
   │      c. Write Financial Transaction Ledger Record
```

---

## 2. Server-Authoritative Wallet Checkout

- **Authoritative Calculations:** Price, discounts, taxes, and fees are calculated exclusively on the backend (`wallet.service.ts` & `grounds.service.ts`).
- **Wallet PIN Verification:** Pin hashing uses PBKDF2 / BCrypt with attempt limiting.
- **Idempotency:** Unique idempotency keys prevent duplicate wallet deductions or top-ups.
