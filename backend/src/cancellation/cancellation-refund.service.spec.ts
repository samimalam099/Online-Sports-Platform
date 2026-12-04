import { ForbiddenException } from '@nestjs/common';
import { Role } from '@prisma/client';
import { CancellationRefundService } from './cancellation-refund.service';

describe('CancellationRefundService cancellation quotes', () => {
  afterEach(() => jest.useRealTimers());

  it('uses India-local booking time and customer policy for owner-role customers', async () => {
    jest.useFakeTimers().setSystemTime(new Date('2026-01-01T00:00:00.000Z'));
    const booking = {
      status: 'CONFIRMED',
      userId: 'customer-id',
      ground: { ownerId: 'other-owner-id' },
      bookingDate: new Date('2026-01-02T00:00:00.000Z'),
      startTime: '10:00 AM',
      venueName: 'Test Ground',
      amount: 100,
    };
    const prisma = {
      booking: { findUnique: jest.fn().mockResolvedValue(booking) },
      coachBooking: { findUnique: jest.fn() },
      policyVersion: { findFirst: jest.fn().mockResolvedValue(null) },
    };
    const service = new CancellationRefundService(prisma as any, {} as any);

    const quote = await service.calculateCancellationQuote(
      'booking-id',
      'customer-id',
      Role.GROUND_OWNER,
    );

    expect(quote.scheduledStartTime).toBe('2026-01-02T04:30:00.000Z');
    expect(quote.applicableRule).toBe('RULE_A_100_PERCENT');
  });

  it('applies the owner cancellation rule only to the actual ground owner', async () => {
    const booking = {
      status: 'CONFIRMED',
      userId: 'customer-id',
      ground: { ownerId: 'owner-id' },
      bookingDate: new Date('2026-01-02T00:00:00.000Z'),
      startTime: '10:00',
      venueName: 'Test Ground',
      amount: 100,
    };
    const prisma = {
      booking: { findUnique: jest.fn().mockResolvedValue(booking) },
      coachBooking: { findUnique: jest.fn() },
      policyVersion: { findFirst: jest.fn().mockResolvedValue(null) },
    };
    const service = new CancellationRefundService(prisma as any, {} as any);

    const quote = await service.calculateCancellationQuote(
      'booking-id',
      'owner-id',
      Role.GROUND_OWNER,
    );

    expect(quote.applicableRule).toBe('RULE_D_OWNER_CANCEL');
    expect(quote.refundPercentage).toBe(100);
  });

  it('rejects a user who is neither the coach booking player nor coach', async () => {
    const prisma = {
      booking: { findUnique: jest.fn().mockResolvedValue(null) },
      coachBooking: {
        findUnique: jest.fn().mockResolvedValue({
          status: 'CONFIRMED',
          playerId: 'player-id',
          coach: { userId: 'coach-id' },
        }),
      },
      policyVersion: { findFirst: jest.fn() },
    };
    const service = new CancellationRefundService(prisma as any, {} as any);

    await expect(
      service.calculateCancellationQuote('coach-booking-id', 'attacker-id', Role.PLAYER),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('returns refund status for coach bookings and rejects unrelated users', async () => {
    const prisma = {
      booking: { findUnique: jest.fn().mockResolvedValue(null) },
      coachBooking: {
        findUnique: jest.fn().mockResolvedValue({
          status: 'CONFIRMED',
          playerId: 'player-id',
          coach: { userId: 'coach-id' },
        }),
      },
      cancellationRequest: { findFirst: jest.fn().mockResolvedValue(null) },
    };
    const service = new CancellationRefundService(prisma as any, {} as any);

    await expect(
      service.getBookingRefundStatus('coach-booking-id', 'player-id', Role.PLAYER),
    ).resolves.toMatchObject({
      bookingId: 'coach-booking-id',
      isCancelled: false,
      status: 'CONFIRMED',
    });

    await expect(
      service.getBookingRefundStatus('coach-booking-id', 'attacker-id', Role.PLAYER),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('credits an approved refund before marking its transaction successful', async () => {
    const refund = {
      id: 'refund-id',
      amountPaise: 5000,
      provider: 'WALLET_INSTANT_CREDIT',
      idempotencyKey: 'refund-cancellation-id',
      status: 'PENDING',
    };
    const cancellation = {
      id: 'cancellation-id',
      userId: 'player-id',
      status: 'APPROVED',
      refundAmountPaise: 5000,
      eligibleAmountPaise: 5000,
      refundPercentage: 100,
      refundTransactions: [refund],
      booking: {
        venueName: 'Test Ground',
        groundBaseAmountPaise: 5000,
        ground: { ownerId: 'owner-id' },
      },
    };
    const prisma = {
      cancellationRequest: {
        findUnique: jest.fn().mockResolvedValue(cancellation),
        update: jest.fn().mockResolvedValue({ ...cancellation, status: 'PROCESSED' }),
      },
      refundTransaction: { update: jest.fn().mockResolvedValue({ ...refund }) },
      policyAuditLog: { create: jest.fn().mockResolvedValue({}) },
      notification: { create: jest.fn().mockResolvedValue({}) },
    };
    const walletService = {
      debitPartnerCancellationRefund: jest.fn().mockResolvedValue({ id: 'partner-debit' }),
      processRefundToWallet: jest.fn().mockResolvedValue({ id: 'wallet-credit' }),
    };
    const service = new CancellationRefundService(prisma as any, walletService as any);

    await service.adminReviewRefund('cancellation-id', 'admin-id', {
      action: 'APPROVE',
      reason: 'Approved',
    });

    expect(walletService.processRefundToWallet).toHaveBeenCalledWith(
      'player-id',
      'cancellation-id',
      5000,
      'Approved',
    );
    expect(walletService.processRefundToWallet.mock.invocationCallOrder[0]).toBeLessThan(
      walletService.debitPartnerCancellationRefund.mock.invocationCallOrder[0],
    );
    expect(prisma.refundTransaction.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ status: 'SUCCESS' }),
      }),
    );
  });

  it('does not mark an approved refund successful when wallet credit fails', async () => {
    const refund = {
      id: 'refund-id',
      amountPaise: 5000,
      provider: 'WALLET_INSTANT_CREDIT',
      idempotencyKey: 'refund-cancellation-id',
      status: 'PENDING',
    };
    const prisma = {
      cancellationRequest: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'cancellation-id',
          userId: 'player-id',
          status: 'APPROVED',
          refundAmountPaise: 5000,
          refundPercentage: 100,
          refundTransactions: [refund],
          booking: {
            venueName: 'Test Ground',
            groundBaseAmountPaise: 5000,
            ground: { ownerId: 'owner-id' },
          },
        }),
        update: jest.fn(),
      },
      refundTransaction: { update: jest.fn() },
      policyAuditLog: { create: jest.fn() },
      notification: { create: jest.fn() },
    };
    const walletService = {
      debitPartnerCancellationRefund: jest.fn().mockResolvedValue({ id: 'partner-debit' }),
      processRefundToWallet: jest.fn().mockRejectedValue(new Error('wallet unavailable')),
    };
    const service = new CancellationRefundService(prisma as any, walletService as any);

    await expect(
      service.adminReviewRefund('cancellation-id', 'admin-id', {
        action: 'APPROVE',
        reason: 'Approved',
      }),
    ).rejects.toThrow('wallet unavailable');
    expect(prisma.refundTransaction.update).not.toHaveBeenCalled();
    expect(prisma.cancellationRequest.update).not.toHaveBeenCalled();
    expect(walletService.debitPartnerCancellationRefund).not.toHaveBeenCalled();
  });

  it('credits only the override delta and debits the partner for that delta', async () => {
    const cancellation = {
      id: 'cancellation-id',
      userId: 'player-id',
      status: 'PROCESSED',
      refundAmountPaise: 25000,
      eligibleAmountPaise: 50000,
      refundPercentage: 50,
      refundTransactions: [{
        id: 'original-refund',
        provider: 'WALLET_INSTANT_CREDIT',
        idempotencyKey: 'refund-cancellation-id',
        amountPaise: 25000,
        status: 'SUCCESS',
      }],
      booking: {
        venueName: 'Test Ground',
        groundBaseAmountPaise: 50000,
        ground: { ownerId: 'owner-id' },
      },
    };
    const prisma = {
      cancellationRequest: {
        findUnique: jest.fn().mockResolvedValue(cancellation),
        update: jest.fn().mockResolvedValue({ ...cancellation }),
      },
      refundTransaction: {
        update: jest.fn().mockResolvedValue({}),
        findUnique: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({
          id: 'override-refund',
          amountPaise: 15000,
        }),
      },
      walletTransaction: {
        findMany: jest.fn()
          .mockResolvedValueOnce([{ referenceId: 'cancellation-id', amountPaise: 25000 }])
          .mockResolvedValueOnce([{ amountPaise: 25000 }]),
      },
      policyAuditLog: { create: jest.fn().mockResolvedValue({}) },
      notification: { create: jest.fn().mockResolvedValue({}) },
    };
    const walletService = {
      debitPartnerCancellationRefund: jest.fn().mockResolvedValue({ id: 'partner-debit' }),
      processRefundToWallet: jest.fn().mockResolvedValue({ id: 'wallet-credit' }),
    };
    const service = new CancellationRefundService(prisma as any, walletService as any);

    await service.adminReviewRefund('cancellation-id', 'admin-id', {
      action: 'OVERRIDE',
      reason: 'Exceptional refund',
      overrideRefundPercent: 80,
    });

    expect(walletService.debitPartnerCancellationRefund).toHaveBeenCalledWith({
      ownerId: 'owner-id',
      refundAmountRupees: 150,
      cancellationId: 'admin_override_cancellation-id_40000',
      itemName: 'Test Ground',
    });
    expect(walletService.processRefundToWallet).toHaveBeenCalledWith(
      'player-id',
      'admin_override_cancellation-id_40000',
      15000,
      'Exceptional refund',
    );
    expect(walletService.processRefundToWallet.mock.invocationCallOrder[0]).toBeLessThan(
      walletService.debitPartnerCancellationRefund.mock.invocationCallOrder[0],
    );
  });
});
