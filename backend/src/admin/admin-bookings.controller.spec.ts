import { BadRequestException } from '@nestjs/common';
import { Role } from '@prisma/client';
import { AdminBookingsController } from './admin-bookings.controller';
import { PrismaService } from '../prisma/prisma.service';
import { CancellationRefundService } from '../cancellation/cancellation-refund.service';

describe('AdminBookingsController', () => {
  it('uses the cancellation and refund workflow for admin cancellations', async () => {
    const cancellationService = {
      cancelBooking: jest.fn().mockResolvedValue({ message: 'cancelled' }),
    };
    const prisma = {
      academyMembership: { findUnique: jest.fn().mockResolvedValue(null) },
    };
    const controller = new AdminBookingsController(
      prisma as unknown as PrismaService,
      cancellationService as unknown as CancellationRefundService,
    );

    await controller.updateStatus(
      'booking-id',
      { status: 'CANCELLED', reason: 'Venue unavailable' },
      'admin-id',
    );

    expect(cancellationService.cancelBooking).toHaveBeenCalledWith(
      'booking-id',
      'admin-id',
      Role.ADMIN,
      'Venue unavailable',
    );
  });

  it('does not confirm academy memberships through booking status moderation', async () => {
    const cancellationService = { cancelBooking: jest.fn() };
    const prisma = {
      booking: { findUnique: jest.fn().mockResolvedValue(null) },
      coachBooking: { findUnique: jest.fn().mockResolvedValue(null) },
      academyMembership: {
        findUnique: jest.fn().mockResolvedValue({ id: 'membership-id' }),
      },
    };
    const controller = new AdminBookingsController(
      prisma as unknown as PrismaService,
      cancellationService as unknown as CancellationRefundService,
    );

    await expect(
      controller.updateStatus('membership-id', { status: 'CONFIRMED' }, 'admin-id'),
    ).rejects.toBeInstanceOf(BadRequestException);
  });
});
