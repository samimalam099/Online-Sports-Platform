import { BadRequestException } from '@nestjs/common';
import { validate } from 'class-validator';
import {
  GroundVerificationStatus,
  Role,
  TransactionStatus,
  TransactionType,
  WalletTransactionCategory,
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { GroundsService } from './grounds.service';
import { UpdateGroundDto } from './dto/update-ground.dto';

describe('GroundsService slot reservations', () => {
  it('validates update fields inherited from CreateGroundDto', async () => {
    const dto = Object.assign(new UpdateGroundDto(), { pricePerHour: -1 });
    const errors = await validate(dto);

    expect(errors.some((error) => error.property === 'pricePerHour')).toBe(true);
  });

  it('rejects a reservation that overlaps an existing booking', async () => {
    const bookingDate = new Date(Date.now() + 2 * 24 * 60 * 60 * 1000)
      .toISOString()
      .slice(0, 10);
    const ground = {
      id: 'ground-id',
      isActive: true,
      verificationStatus: GroundVerificationStatus.VERIFIED,
      pricePerHour: 500,
      weekendPrice: 600,
      peakHourPrice: 700,
      openingTime: '06:00',
      closingTime: '23:00',
    };
    const tx = {
      $queryRaw: jest.fn().mockResolvedValue([]),
      groundBookingReservation: {
        deleteMany: jest.fn().mockResolvedValue({ count: 0 }),
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn(),
      },
      booking: {
        findMany: jest.fn().mockResolvedValue([
          {
            bookingDate: new Date(`${bookingDate}T00:00:00.000Z`),
            startTime: '08:00',
            endTime: '09:00',
          },
        ]),
      },
    };
    const prisma = {
      ground: { findUnique: jest.fn().mockResolvedValue(ground) },
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest.fn(
        (callback: (transaction: typeof tx) => Promise<unknown>) => callback(tx),
      ),
    };
    const service = new GroundsService(
      prisma as unknown as PrismaService,
      {} as any,
      {} as any,
      {} as any,
    );

    await expect(
      service.createReservation('user-id', ground.id, {
        resourceId: `res_${ground.id}_main`,
        slots: [{ bookingDate, startTime: '08:00', endTime: '09:00' }],
      }),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(tx.groundBookingReservation.create).not.toHaveBeenCalled();
  });

  it('invalidates a paid reservation before refunding a mismatched booking request', async () => {
    const bookingDate = new Date(Date.now() + 2 * 24 * 60 * 60 * 1000)
      .toISOString()
      .slice(0, 10);
    const ground = {
      id: 'ground-id',
      name: 'Test Ground',
      city: 'Pune',
      ownerId: null,
      isActive: true,
      verificationStatus: GroundVerificationStatus.VERIFIED,
      pricePerHour: 100,
      weekendPrice: 100,
      peakHourPrice: 100,
      openingTime: '06:00',
      closingTime: '23:00',
    };
    const payment = {
      id: 'payment-id',
      userId: 'user-id',
      type: TransactionType.DEBIT,
      category: WalletTransactionCategory.BOOKING_PAYMENT,
      status: TransactionStatus.SUCCESS,
      referenceType: 'GROUND_BOOKING',
      referenceId: 'reservation-id',
      amount: 120.36,
      amountPaise: 12036,
    };
    const reservation = {
      id: 'reservation-id',
      userId: 'user-id',
      groundId: ground.id,
      resourceId: `res_${ground.id}_main`,
      status: 'HELD',
      expiresAt: new Date(Date.now() + 10 * 60 * 1000),
      totalAmountPaise: 12036,
      slots: [{ bookingDate, startTime: '08:00', endTime: '09:00' }],
    };
    const bookingTx = {
      $queryRaw: jest.fn().mockResolvedValue([]),
      walletTransaction: { findUnique: jest.fn().mockResolvedValue(payment) },
      booking: { findUnique: jest.fn().mockResolvedValue(null) },
      groundBookingReservation: {
        findUnique: jest.fn().mockResolvedValue(reservation),
      },
    };
    const refundTx = {
      groundBookingReservation: {
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
    };
    const prisma = {
      ground: { findUnique: jest.fn().mockResolvedValue(ground) },
      user: { findUnique: jest.fn().mockResolvedValue({ id: 'user-id' }) },
      $transaction: jest
        .fn()
        .mockImplementationOnce(
          (callback: (transaction: typeof bookingTx) => Promise<unknown>) =>
            callback(bookingTx),
        )
        .mockImplementationOnce(
          (callback: (transaction: typeof refundTx) => Promise<unknown>) =>
            callback(refundTx),
        ),
      groundBookingReservation: {
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
    };
    const walletService = {
      processRefundToWallet: jest.fn().mockResolvedValue({}),
    };
    const service = new GroundsService(
      prisma as unknown as PrismaService,
      {} as any,
      {} as any,
      walletService as any,
    );

    await expect(
      service.createBooking('user-id', ground.id, {
        reservationId: reservation.id,
        paymentId: payment.id,
        resourceId: reservation.resourceId,
        dateSlots: [
          { bookingDate, startTime: '09:00', endTime: '10:00' },
        ],
      }),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(refundTx.groundBookingReservation.updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({
          status: { in: ['HELD', 'PAID_PENDING_CONFIRMATION', 'REFUND_PENDING'] },
        }),
        data: { status: 'REFUND_PENDING' },
      }),
    );
    expect(walletService.processRefundToWallet).toHaveBeenCalledWith(
      'user-id',
      'reservation-id',
      12036,
      expect.any(String),
    );
    expect(prisma.groundBookingReservation.updateMany).toHaveBeenCalledWith({
      where: { id: 'reservation-id', status: 'REFUND_PENDING' },
      data: { status: 'REFUNDED' },
    });
  });

  it('does not allow ground owners to change ownership or verification fields', async () => {
    const ground = {
      id: 'ground-id',
      ownerId: 'owner-id',
      address: 'Main Road',
      city: 'Pune',
      latitude: null,
      longitude: null,
    };
    const update = jest.fn().mockResolvedValue(ground);
    const prisma = {
      ground: {
        findUnique: jest.fn().mockResolvedValue(ground),
        update,
      },
    };
    const service = new GroundsService(
      prisma as unknown as PrismaService,
      {} as any,
      {} as any,
      {} as any,
    );

    await service.update(
      ground.id,
      {
        name: 'Updated Ground',
        ownerId: 'attacker-id',
        isVerified: true,
        verificationStatus: GroundVerificationStatus.VERIFIED,
        rejectionReason: null,
      } as any,
      ground.ownerId,
      Role.GROUND_OWNER,
    );

    expect(update).toHaveBeenCalledWith({
      where: { id: ground.id },
      data: { name: 'Updated Ground' },
    });
  });
});
