import { Test, TestingModule } from '@nestjs/testing';
import { BadRequestException, UnauthorizedException, NotFoundException } from '@nestjs/common';
import { Role } from '@prisma/client';
import { GroundsService } from '../src/grounds/grounds.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { NotificationsService } from '../src/notifications/notifications.service';
import { CancellationRefundService } from '../src/cancellation/cancellation-refund.service';
import { WalletService } from '../src/wallet/wallet.service';
import { LocationsService } from '../src/locations/locations.service';

describe('GroundsService security', () => {
  let service: GroundsService;

  const mockPrisma = {
    user: { findUnique: jest.fn() },
    ground: { findUnique: jest.fn(), create: jest.fn() },
    booking: { findMany: jest.fn() },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        GroundsService,
        { provide: PrismaService, useValue: mockPrisma },
        { provide: NotificationsService, useValue: {} },
        { provide: CancellationRefundService, useValue: {} },
        { provide: WalletService, useValue: {} },
        { provide: LocationsService, useValue: {} },
      ],
    }).compile();

    service = module.get<GroundsService>(GroundsService);
    jest.clearAllMocks();
  });

  describe('getUserBookings', () => {
    it.each(['', 'current_user', 'guest', undefined])(
      'rejects invalid identity: %s',
      async (userId) => {
        await expect(service.getUserBookings(userId as string))
          .rejects.toThrow(UnauthorizedException);

        expect(mockPrisma.user.findUnique).not.toHaveBeenCalled();
        expect(mockPrisma.booking.findMany).not.toHaveBeenCalled();
      },
    );

    it('rejects an unknown user account', async () => {
      mockPrisma.user.findUnique.mockResolvedValueOnce(null);

      await expect(service.getUserBookings('unknown-user'))
        .rejects.toThrow(NotFoundException);

      expect(mockPrisma.booking.findMany).not.toHaveBeenCalled();
    });

    it('fetches only the authenticated user ground bookings', async () => {
      mockPrisma.user.findUnique.mockResolvedValueOnce({ id: 'user-123' });
      mockPrisma.booking.findMany.mockResolvedValueOnce([]);

      await service.getUserBookings('user-123');

      expect(mockPrisma.booking.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { userId: 'user-123', bookingType: 'GROUND' },
        }),
      );
    });
  });

  describe('createBooking identity validation', () => {
    it.each(['', 'current_user', 'guest', undefined])(
      'rejects invalid identity: %s',
      async (userId) => {
        mockPrisma.ground.findUnique.mockResolvedValueOnce({
          id: 'ground-123',
          isActive: true,
          verificationStatus: 'VERIFIED',
        });

        await expect(
          service.createBooking(userId as string, 'ground-123', {} as any),
        ).rejects.toThrow(UnauthorizedException);

        expect(mockPrisma.user.findUnique).not.toHaveBeenCalled();
      },
    );

    it('rejects an unknown user account', async () => {
      mockPrisma.ground.findUnique.mockResolvedValueOnce({
        id: 'ground-123',
        isActive: true,
        verificationStatus: 'VERIFIED',
      });
      mockPrisma.user.findUnique.mockResolvedValueOnce(null);

      await expect(
        service.createBooking('unknown-user', 'ground-123', {} as any),
      ).rejects.toThrow(NotFoundException);
    });

    describe('admin ground ownership', () => {
      it('does not silently assign a platform-owned ground to the admin account', async () => {
        mockPrisma.ground.create.mockResolvedValueOnce({ id: 'ground-id' });

        await service.create({ name: 'Platform Ground' } as any, 'admin-id', Role.ADMIN);

        expect(mockPrisma.ground.create).toHaveBeenCalledWith(
          expect.objectContaining({
            data: expect.objectContaining({ ownerId: null }),
          }),
        );
      });

      it('rejects assigning a ground to a non-ground-owner account', async () => {
        mockPrisma.user.findUnique.mockResolvedValueOnce({ id: 'player-id', role: Role.PLAYER });

        await expect(
          service.create({ name: 'Partner Ground', ownerId: 'player-id' } as any, 'admin-id', Role.ADMIN),
        ).rejects.toBeInstanceOf(BadRequestException);
        expect(mockPrisma.ground.create).not.toHaveBeenCalled();
      });
    });
  });
});
