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
});
