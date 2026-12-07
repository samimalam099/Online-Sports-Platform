import { PrismaService } from '../prisma/prisma.service';
import { WalletService } from './wallet.service';
import * as crypto from 'crypto';

describe('WalletService.getWallet', () => {
  it('does not expose the wallet PIN hash in the wallet response', async () => {
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }),
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'wallet-id',
          userId: 'user-id',
          balance: 900,
          lockedAmount: 100,
          currency: 'INR',
          totalAdded: 1000,
          totalSpent: 0,
          totalRefunded: 0,
          totalWithdrawn: 0,
          pinHash: 'sensitive-hash',
          isPinEnabled: true,
          pinSetAt: new Date('2026-01-01T00:00:00.000Z'),
          transactions: [],
          withdrawals: [{ status: 'PENDING', amount: 100 }],
        }),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    const wallet = await service.getWallet('user-id');

    expect(wallet).not.toHaveProperty('pinHash');
    expect(wallet.isPinEnabled).toBe(true);
    expect(wallet.balance).toBe(900);
    expect(wallet.availableBalance).toBe(900);
    expect(wallet.lockedAmount).toBe(100);
    expect(wallet.pendingWithdrawalAmount).toBe(100);
  });
});

describe('WalletService.requestWithdrawal', () => {
  it.each(['1234', '123456'])(
    'rejects the hard-coded PIN %s when it does not match the user PIN',
    async (pin) => {
      const prisma = {
        user: {
          findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }),
        },
        wallet: {
          findUnique: jest.fn().mockResolvedValue({
            pinHash: 'user-specific-pin-hash',
            isPinEnabled: true,
          }),
        },
        $transaction: jest.fn(),
      };
      const service = new WalletService(prisma as unknown as PrismaService);

      await expect(
        service.requestWithdrawal('user-id', { amount: 100, pin }),
      ).rejects.toThrow('Invalid Security PIN. Withdrawal rejected.');
      expect(prisma.$transaction).not.toHaveBeenCalled();
    },
  );

  it('submits manual withdrawal request as PENDING for admin review without RazorpayX', async () => {
    const tx = {
      wallet: {
        findUnique: jest.fn().mockResolvedValue({ id: 'w1', userId: 'user-id', balance: 1000 }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        findUniqueOrThrow: jest.fn().mockResolvedValue({ id: 'w1', balance: 500, lockedAmount: 500 }),
      },
      withdrawalRequest: {
        create: jest.fn().mockResolvedValue({ id: 'wd-1', amount: 500, status: 'PENDING' }),
      },
      walletTransaction: {
        create: jest.fn().mockResolvedValue({ id: 'tx-wd-1' }),
      },
    };
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({ id: 'user-id', name: 'Test User', email: 't@test.local', mobile: '9999999999' }),
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({ id: 'w1', userId: 'user-id', balance: 1000, isPinEnabled: false, refundLiabilityPaise: 0 }),
      },
      $transaction: jest.fn((cb) => cb(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    const res = await service.requestWithdrawal('user-id', { amount: 500, upiId: 'user@upi' });
    expect(res.status).toBe('PENDING');
    expect(res.withdrawalId).toBe('wd-1');
    expect(res.remainingBalance).toBe(500);
  });
});

describe('WalletService.verifyTopup', () => {
  it('rejects fabricated payment IDs and signatures without calling Razorpay', async () => {
    const previousKeyId = process.env.RAZORPAY_KEY_ID;
    const previousSecret = process.env.RAZORPAY_KEY_SECRET;
    process.env.RAZORPAY_KEY_ID = 'rzp_test_key';
    process.env.RAZORPAY_KEY_SECRET = 'test-secret';
    const fetch = jest.spyOn(globalThis, 'fetch');
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }),
      },
      topupOrder: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'order-row-id',
          orderId: 'order_real',
          userId: 'user-id',
          walletId: 'wallet-id',
          amount: 500,
          status: 'PENDING',
        }),
      },
    };

    try {
      const service = new WalletService(prisma as unknown as PrismaService);
      await expect(
        service.verifyTopup('user-id', {
          orderId: 'order_real',
          paymentId: 'pay_plx_fabricated',
          signature: 'a'.repeat(64),
        }),
      ).rejects.toThrow('Invalid payment signature verification failed');
      expect(fetch).not.toHaveBeenCalled();
    } finally {
      fetch.mockRestore();
      if (previousKeyId === undefined) delete process.env.RAZORPAY_KEY_ID;
      else process.env.RAZORPAY_KEY_ID = previousKeyId;
      if (previousSecret === undefined) delete process.env.RAZORPAY_KEY_SECRET;
      else process.env.RAZORPAY_KEY_SECRET = previousSecret;
    }
  });

  it('checks Razorpay signature and payment order, amount, and captured status', async () => {
    const previousKeyId = process.env.RAZORPAY_KEY_ID;
    const previousSecret = process.env.RAZORPAY_KEY_SECRET;
    process.env.RAZORPAY_KEY_ID = 'rzp_test_key';
    process.env.RAZORPAY_KEY_SECRET = 'test-secret';
    const orderId = 'order_real';
    const paymentId = 'pay_real';
    const signature = crypto
      .createHmac('sha256', 'test-secret')
      .update(`${orderId}|${paymentId}`)
      .digest('hex');
    const fetch = jest.spyOn(globalThis, 'fetch').mockResolvedValue({
      ok: true,
      json: async () => ({
        id: paymentId,
        order_id: orderId,
        amount: 50000,
        currency: 'INR',
        status: 'captured',
      }),
    } as Response);
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }),
      },
      topupOrder: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'order-row-id',
          orderId,
          userId: 'user-id',
          walletId: 'wallet-id',
          amount: 500,
          status: 'PENDING',
        }),
      },
      $transaction: jest.fn((callback) =>
        callback({
          topupOrder: { updateMany: jest.fn().mockResolvedValue({ count: 1 }) },
          wallet: { update: jest.fn().mockResolvedValue({ balance: 500 }) },
          walletTransaction: {
            create: jest.fn().mockResolvedValue({ id: 'wallet-transaction-id' }),
          },
        }),
      ),
    };

    try {
      const service = new WalletService(prisma as unknown as PrismaService);
      const result = await service.verifyTopup('user-id', {
        orderId,
        paymentId,
        signature,
      });
      expect(result.amountAdded).toBe(500);
      expect(result.transactionId).toBe('wallet-transaction-id');
      expect(fetch).toHaveBeenCalledTimes(1);
      expect(String(fetch.mock.calls[0][0])).toContain(`/payments/${paymentId}`);
    } finally {
      fetch.mockRestore();
      if (previousKeyId === undefined) delete process.env.RAZORPAY_KEY_ID;
      else process.env.RAZORPAY_KEY_ID = previousKeyId;
      if (previousSecret === undefined) delete process.env.RAZORPAY_KEY_SECRET;
      else process.env.RAZORPAY_KEY_SECRET = previousSecret;
    }
  });
});

describe('WalletService.payFromWallet & PIN Security (Phase 2)', () => {
  it('rejects client amount tampering against server-authoritative registration fee', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      tournamentRegistration: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'reg-1',
          paymentStatus: 'UNPAID',
          paymentAmount: 500,
          team: { organizerId: 'user-id' },
          tournament: { entryFee: 500 },
        }),
      },
      wallet: { findUnique: jest.fn(), updateMany: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 1,
        referenceId: 'reg-1',
        referenceType: 'TOURNAMENT_REGISTRATION',
        idempotencyKey: 'idem-key-tamper-1',
      }),
    ).rejects.toThrow('Payment amount mismatch with server-calculated payable amount');
    expect(tx.wallet.updateMany).not.toHaveBeenCalled();
  });

  it('rejects idempotencyKey reuse across different payment references', async () => {
    const tx = {
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'txn-1',
          referenceId: 'reg-1',
          referenceType: 'TOURNAMENT_REGISTRATION',
          amount: 500,
          balanceAfter: 100,
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'reg-2',
        referenceType: 'TOURNAMENT_REGISTRATION',
        idempotencyKey: 'idem-key-1',
      }),
    ).rejects.toThrow('Idempotency key already used for a different payment reference');
  });

  it('requires oldPin when updating an existing wallet PIN', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'wallet-1',
          userId: 'user-id',
          pinHash: 'existing-hash',
        }),
        update: jest.fn(),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.setWalletPin('user-id', { pin: '5678' }),
    ).rejects.toThrow('Existing PIN is required to update your wallet PIN');
    expect(prisma.wallet.update).not.toHaveBeenCalled();
  });

  it('requires current PIN when disabling wallet PIN protection', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'wallet-1',
          userId: 'user-id',
          pinHash: 'existing-hash',
          isPinEnabled: true,
        }),
        update: jest.fn(),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.updatePinSettings('user-id', { isPinEnabled: false }),
    ).rejects.toThrow('Current wallet PIN is required to disable PIN protection');
    expect(prisma.wallet.update).not.toHaveBeenCalled();
  });

  it('rejects expired ground reservations in payFromWallet', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      groundBookingReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'res-1',
          userId: 'user-id',
          status: 'HELD',
          expiresAt: new Date(Date.now() - 60_000),
          totalAmountPaise: 50000,
        }),
      },
      wallet: { updateMany: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'res-1',
        referenceType: 'GROUND_RESERVATION',
        idempotencyKey: 'idem-key-exp-1',
      }),
    ).rejects.toThrow('Reservation has expired. Please select your slots again.');
    expect(tx.wallet.updateMany).not.toHaveBeenCalled();
  });

  it('rejects unauthorized ground reservation ownership in payFromWallet', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      groundBookingReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'res-1',
          userId: 'other-user',
          status: 'HELD',
          expiresAt: new Date(Date.now() + 60_000),
          totalAmountPaise: 50000,
        }),
      },
      wallet: { updateMany: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'res-1',
        referenceType: 'GROUND_RESERVATION',
        idempotencyKey: 'idem-key-own-1',
      }),
    ).rejects.toThrow('You are not authorized to pay for this reservation');
  });

  it('rejects already-paid marketplace orders in payFromWallet', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'ord-1',
          userId: 'user-id',
          paymentStatus: 'PAID',
          status: 'CONFIRMED',
          totalAmount: 1000,
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 1000,
        referenceId: 'ord-1',
        referenceType: 'MARKETPLACE_ORDER',
        idempotencyKey: 'idem-key-ord-1',
      }),
    ).rejects.toThrow('Order is already paid');
  });

  it('enforces wallet PIN on payFromWallet when isPinEnabled is true', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'ord-2',
          userId: 'user-id',
          paymentStatus: 'PENDING',
          status: 'PENDING',
          totalAmount: 500,
        }),
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-1',
          userId: 'user-id',
          balance: 1000,
          isPinEnabled: true,
          pinHash: 'scrypt:salt:hash',
        }),
        updateMany: jest.fn(),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'ord-2',
        referenceType: 'MARKETPLACE_ORDER',
        idempotencyKey: 'idem-key-pin-1',
      }),
    ).rejects.toThrow('Wallet PIN is required to complete this payment.');
    expect(tx.wallet.updateMany).not.toHaveBeenCalled();
  });

  it('locks wallet PIN verification when pinLockedUntil is in the future', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-1',
          userId: 'user-id',
          pinHash: 'scrypt:salt:hash',
          pinFailedAttempts: 5,
          pinLockedUntil: new Date(Date.now() + 60_000),
        }),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.verifyWalletPin('user-id', { pin: '1234' }),
    ).rejects.toThrow('Wallet PIN temporarily locked due to too many failed attempts');
  });

  it('transitions HELD ground reservation to PAID_PENDING_CONFIRMATION (not CONFIRMED) on wallet pay', async () => {
    const resUpdateMany = jest.fn().mockResolvedValue({ count: 1 });
    const tx = {
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({ id: 'txn-res-1' }),
      },
      groundBookingReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'res-1',
          userId: 'user-id',
          status: 'HELD',
          expiresAt: new Date(Date.now() + 60_000),
          totalAmountPaise: 50000,
        }),
        updateMany: resUpdateMany,
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-1',
          userId: 'user-id',
          balance: 1000,
          isPinEnabled: false,
          pinHash: null,
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        findUniqueOrThrow: jest.fn().mockResolvedValue({
          id: 'w-1',
          balance: 500,
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      notification: { create: jest.fn().mockResolvedValue({}) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    const out = await service.payFromWallet('user-id', {
      amount: 500,
      referenceId: 'res-1',
      referenceType: 'GROUND_BOOKING',
      idempotencyKey: 'idem-key-grd-1',
    });

    expect(out.transactionId).toBe('txn-res-1');
    expect(resUpdateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({ id: 'res-1', status: 'HELD' }),
        data: { status: 'PAID_PENDING_CONFIRMATION' },
      }),
    );
  });

  it('rejects tournament payment when tournament registration deadline has expired', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      tournamentRegistration: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'reg-exp',
          status: 'PENDING',
          paymentStatus: 'UNPAID',
          paymentAmount: 500,
          team: { organizerId: 'user-id' },
          tournament: {
            status: 'REGISTRATION_OPEN',
            entryFee: 500,
            registrationEnd: new Date(Date.now() - 60_000),
          },
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'reg-exp',
        referenceType: 'TOURNAMENT_REGISTRATION',
        idempotencyKey: 'idem-key-tourn-exp',
      }),
    ).rejects.toThrow('Tournament registration deadline has expired');
  });

  it('records refundLiabilityPaise instead of creating a negative partner wallet balance', async () => {
    const walletUpdate = jest.fn().mockResolvedValue({ id: 'w-partner', balance: 0 });
    const txnCreate = jest.fn().mockResolvedValue({ id: 'txn-liab-1' });
    const tx = {
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: txnCreate,
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-partner',
          userId: 'partner-1',
          balance: 100,
          refundLiabilityPaise: 0,
        }),
        update: walletUpdate,
      },
    };
    const prisma = {
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await service.debitPartnerCancellationRefund({
      ownerId: 'partner-1',
      refundAmountRupees: 250,
      cancellationId: 'cancel-1',
      itemName: 'Turf Booking',
    });

    expect(walletUpdate).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          balance: { decrement: 100 },
          refundLiabilityPaise: { increment: 15000 },
        }),
      }),
    );
  });

  it('blocks partner withdrawal when refundLiabilityPaise is positive', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'partner-1' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-partner',
          userId: 'partner-1',
          balance: 500,
          refundLiabilityPaise: 15000,
        }),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.requestWithdrawal('partner-1', { amount: 200 }),
    ).rejects.toThrow('Withdrawal blocked: You have an outstanding refund liability');
  });
});

describe('WalletService.initiateTopup', () => {
  it('fails closed when Razorpay credentials are missing, including in development', async () => {
    const previousKeyId = process.env.RAZORPAY_KEY_ID;
    const previousSecret = process.env.RAZORPAY_KEY_SECRET;
    delete process.env.RAZORPAY_KEY_ID;
    delete process.env.RAZORPAY_KEY_SECRET;
    const fetch = jest.spyOn(globalThis, 'fetch');
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }),
      },
    };

    try {
      const service = new WalletService(prisma as unknown as PrismaService);
      await expect(
        service.initiateTopup('user-id', {
          amount: 200,
          idempotencyKey: '0123456789abcdef0123456789abcdef',
        }),
      ).rejects.toThrow('RAZORPAY API credentials are not configured');
      expect(fetch).not.toHaveBeenCalled();
    } finally {
      fetch.mockRestore();
      if (previousKeyId === undefined) delete process.env.RAZORPAY_KEY_ID;
      else process.env.RAZORPAY_KEY_ID = previousKeyId;
      if (previousSecret === undefined) delete process.env.RAZORPAY_KEY_SECRET;
      else process.env.RAZORPAY_KEY_SECRET = previousSecret;
    }
  });

  it('rejects test keys in production by default, and allows them when RAZORPAY_MODE=test', async () => {
    const previousNodeEnv = process.env.NODE_ENV;
    const previousMode = process.env.RAZORPAY_MODE;
    const previousKeyId = process.env.RAZORPAY_KEY_ID;
    const previousSecret = process.env.RAZORPAY_KEY_SECRET;
    process.env.NODE_ENV = 'production';
    delete process.env.RAZORPAY_MODE;
    process.env.RAZORPAY_KEY_ID = 'rzp_test_key';
    process.env.RAZORPAY_KEY_SECRET = 'test-secret';

    const fetch = jest.spyOn(globalThis, 'fetch').mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'order_test_1', amount: 20000, currency: 'INR' }),
    } as Response);
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({ id: 'wallet-id', userId: 'user-id' }),
      },
      topupOrder: {
        findUnique: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({
          id: 'topup-1',
          orderId: 'order_test_1',
          amount: 200,
          currency: 'INR',
          paymentMethod: 'RAZORPAY',
          status: 'PENDING',
        }),
      },
    };

    try {
      const service = new WalletService(prisma as unknown as PrismaService);
      await expect(
        service.initiateTopup('user-id', {
          amount: 200,
          idempotencyKey: '0123456789abcdef0123456789abcdef',
        }),
      ).rejects.toThrow('RAZORPAY must use Razorpay live credentials in this environment');

      process.env.RAZORPAY_MODE = 'test';
      const result = await service.initiateTopup('user-id', {
        amount: 200,
        idempotencyKey: '0123456789abcdef0123456789abcdef',
      });
      expect(result.orderId).toBe('order_test_1');
      expect(result.keyId).toBe('rzp_test_key');
    } finally {
      fetch.mockRestore();
      if (previousNodeEnv === undefined) delete process.env.NODE_ENV;
      else process.env.NODE_ENV = previousNodeEnv;
      if (previousMode === undefined) delete process.env.RAZORPAY_MODE;
      else process.env.RAZORPAY_MODE = previousMode;
      if (previousKeyId === undefined) delete process.env.RAZORPAY_KEY_ID;
      else process.env.RAZORPAY_KEY_ID = previousKeyId;
      if (previousSecret === undefined) delete process.env.RAZORPAY_KEY_SECRET;
      else process.env.RAZORPAY_KEY_SECRET = previousSecret;
    }
  });
});

describe('WalletService.payFromWallet & PIN Security (Phase 2)', () => {
  it('rejects client amount tampering against server-authoritative registration fee', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      tournamentRegistration: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'reg-1',
          paymentStatus: 'UNPAID',
          paymentAmount: 500,
          team: { organizerId: 'user-id' },
          tournament: { entryFee: 500 },
        }),
      },
      wallet: { findUnique: jest.fn(), updateMany: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 1,
        referenceId: 'reg-1',
        referenceType: 'TOURNAMENT_REGISTRATION',
        idempotencyKey: 'idem-key-tamper-1',
      }),
    ).rejects.toThrow('Payment amount mismatch with server-calculated payable amount');
    expect(tx.wallet.updateMany).not.toHaveBeenCalled();
  });

  it('rejects idempotencyKey reuse across different payment references', async () => {
    const tx = {
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'txn-1',
          referenceId: 'reg-1',
          referenceType: 'TOURNAMENT_REGISTRATION',
          amount: 500,
          balanceAfter: 100,
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'reg-2',
        referenceType: 'TOURNAMENT_REGISTRATION',
        idempotencyKey: 'idem-key-1',
      }),
    ).rejects.toThrow('Idempotency key already used for a different payment reference');
  });

  it('requires oldPin when updating an existing wallet PIN', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'wallet-1',
          userId: 'user-id',
          pinHash: 'existing-hash',
        }),
        update: jest.fn(),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.setWalletPin('user-id', { pin: '5678' }),
    ).rejects.toThrow('Existing PIN is required to update your wallet PIN');
    expect(prisma.wallet.update).not.toHaveBeenCalled();
  });

  it('requires current PIN when disabling wallet PIN protection', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'wallet-1',
          userId: 'user-id',
          pinHash: 'existing-hash',
          isPinEnabled: true,
        }),
        update: jest.fn(),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.updatePinSettings('user-id', { isPinEnabled: false }),
    ).rejects.toThrow('Current wallet PIN is required to disable PIN protection');
    expect(prisma.wallet.update).not.toHaveBeenCalled();
  });

  it('rejects expired ground reservations in payFromWallet', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      groundBookingReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'res-1',
          userId: 'user-id',
          status: 'HELD',
          expiresAt: new Date(Date.now() - 60_000),
          totalAmountPaise: 50000,
        }),
      },
      wallet: { updateMany: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'res-1',
        referenceType: 'GROUND_RESERVATION',
        idempotencyKey: 'idem-key-exp-1',
      }),
    ).rejects.toThrow('Reservation has expired. Please select your slots again.');
    expect(tx.wallet.updateMany).not.toHaveBeenCalled();
  });

  it('rejects unauthorized ground reservation ownership in payFromWallet', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      groundBookingReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'res-1',
          userId: 'other-user',
          status: 'HELD',
          expiresAt: new Date(Date.now() + 60_000),
          totalAmountPaise: 50000,
        }),
      },
      wallet: { updateMany: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'res-1',
        referenceType: 'GROUND_RESERVATION',
        idempotencyKey: 'idem-key-own-1',
      }),
    ).rejects.toThrow('You are not authorized to pay for this reservation');
  });

  it('rejects already-paid marketplace orders in payFromWallet', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'ord-1',
          userId: 'user-id',
          paymentStatus: 'PAID',
          status: 'CONFIRMED',
          totalAmount: 1000,
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 1000,
        referenceId: 'ord-1',
        referenceType: 'MARKETPLACE_ORDER',
        idempotencyKey: 'idem-key-ord-1',
      }),
    ).rejects.toThrow('Order is already paid');
  });

  it('enforces wallet PIN on payFromWallet when isPinEnabled is true', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'ord-2',
          userId: 'user-id',
          paymentStatus: 'PENDING',
          status: 'PENDING',
          totalAmount: 500,
        }),
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-1',
          userId: 'user-id',
          balance: 1000,
          isPinEnabled: true,
          pinHash: 'scrypt:salt:hash',
        }),
        updateMany: jest.fn(),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'ord-2',
        referenceType: 'MARKETPLACE_ORDER',
        idempotencyKey: 'idem-key-pin-1',
      }),
    ).rejects.toThrow('Wallet PIN is required to complete this payment.');
    expect(tx.wallet.updateMany).not.toHaveBeenCalled();
  });

  it('locks wallet PIN verification when pinLockedUntil is in the future', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-1',
          userId: 'user-id',
          pinHash: 'scrypt:salt:hash',
          pinFailedAttempts: 5,
          pinLockedUntil: new Date(Date.now() + 60_000),
        }),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.verifyWalletPin('user-id', { pin: '1234' }),
    ).rejects.toThrow('Wallet PIN temporarily locked due to too many failed attempts');
  });

  it('transitions HELD ground reservation to PAID_PENDING_CONFIRMATION (not CONFIRMED) on wallet pay', async () => {
    const resUpdateMany = jest.fn().mockResolvedValue({ count: 1 });
    const tx = {
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({ id: 'txn-res-1' }),
      },
      groundBookingReservation: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'res-1',
          userId: 'user-id',
          status: 'HELD',
          expiresAt: new Date(Date.now() + 60_000),
          totalAmountPaise: 50000,
        }),
        updateMany: resUpdateMany,
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-1',
          userId: 'user-id',
          balance: 1000,
          isPinEnabled: false,
          pinHash: null,
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        findUniqueOrThrow: jest.fn().mockResolvedValue({
          id: 'w-1',
          balance: 500,
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      notification: { create: jest.fn().mockResolvedValue({}) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    const out = await service.payFromWallet('user-id', {
      amount: 500,
      referenceId: 'res-1',
      referenceType: 'GROUND_BOOKING',
      idempotencyKey: 'idem-key-grd-1',
    });

    expect(out.transactionId).toBe('txn-res-1');
    expect(resUpdateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({ id: 'res-1', status: 'HELD' }),
        data: { status: 'PAID_PENDING_CONFIRMATION' },
      }),
    );
  });

  it('rejects tournament payment when tournament registration deadline has expired', async () => {
    const tx = {
      walletTransaction: { findFirst: jest.fn().mockResolvedValue(null) },
      tournamentRegistration: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'reg-exp',
          status: 'PENDING',
          paymentStatus: 'UNPAID',
          paymentAmount: 500,
          team: { organizerId: 'user-id' },
          tournament: {
            status: 'REGISTRATION_OPEN',
            entryFee: 500,
            registrationEnd: new Date(Date.now() - 60_000),
          },
        }),
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.payFromWallet('user-id', {
        amount: 500,
        referenceId: 'reg-exp',
        referenceType: 'TOURNAMENT_REGISTRATION',
        idempotencyKey: 'idem-key-tourn-exp',
      }),
    ).rejects.toThrow('Tournament registration deadline has expired');
  });

  it('records refundLiabilityPaise instead of creating a negative partner wallet balance', async () => {
    const walletUpdate = jest.fn().mockResolvedValue({ id: 'w-partner', balance: 0 });
    const txnCreate = jest.fn().mockResolvedValue({ id: 'txn-liab-1' });
    const tx = {
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: txnCreate,
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-partner',
          userId: 'partner-1',
          balance: 100,
          refundLiabilityPaise: 0,
        }),
        update: walletUpdate,
      },
    };
    const prisma = {
      $transaction: jest.fn((fn) => fn(tx)),
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await service.debitPartnerCancellationRefund({
      ownerId: 'partner-1',
      refundAmountRupees: 250,
      cancellationId: 'cancel-1',
      itemName: 'Turf Booking',
    });

    expect(walletUpdate).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          balance: { decrement: 100 },
          refundLiabilityPaise: { increment: 15000 },
        }),
      }),
    );
  });

  it('blocks partner withdrawal when refundLiabilityPaise is positive', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'partner-1' }) },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'w-partner',
          userId: 'partner-1',
          balance: 500,
          refundLiabilityPaise: 15000,
        }),
      },
    };
    const service = new WalletService(prisma as unknown as PrismaService);

    await expect(
      service.requestWithdrawal('partner-1', { amount: 200 }),
    ).rejects.toThrow('Withdrawal blocked: You have an outstanding refund liability');
  });
});
