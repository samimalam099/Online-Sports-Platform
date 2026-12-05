# Playxera Ground Booking Architectural Flow

---

## 1. Booking State Machine & Reservation Lifecycle

```
[Available Slot]
   │
   ├── 1. Reserve Slot (POST /api/v1/grounds/:id/reserve)
   │      (5-minute temporary hold with pessimistic lock)
   │
   ▼
[Slot Held (HELD)]
   │
   ├── 2. Initiate Payment (Wallet / Razorpay)
   │
   ├── 3a. Payment Success ──────────► [Booking Confirmed (CONFIRMED)]
   │                                       │
   │                                       └── Atomic DB Ledger Record
   │
   └── 3b. Expiry / Cancel ──────────► [Slot Released (EXPIRED)]
```

---

## 2. Concurrency Control & Double-Booking Protection

- **Pessimistic Slot Locking:** `GroundBookingReservation` holds slots atomically for 5 minutes during checkout.
- **Prisma Compound Indexing:** `@@index([groundId, bookingDate, status])` eliminates table scan bottlenecks during high-concurrency booking windows.
