import { Test, TestingModule } from '@nestjs/testing';
import { AcademyMembershipService } from '../src/academies/academy-membership.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException, NotFoundException } from '@nestjs/common';

import { NotificationsService } from '../src/notifications/notifications.service';
import { WalletService } from '../src/wallet/wallet.service';

describe('AcademyMembershipService', () => {
  let service: AcademyMembershipService;

  const mockNotificationsService = {
    createNotification: jest.fn().mockResolvedValue({}),
  };

  const mockWalletService = {
    debitWallet: jest.fn().mockResolvedValue({}),
    creditWallet: jest.fn().mockResolvedValue({}),
  };

  const mockPrismaService = {
    playerProfile: {
      findUnique: jest.fn().mockResolvedValue({ id: 'player-1' }),
      create: jest.fn().mockResolvedValue({ id: 'player-1' }),
    },
    academy: {
      findUnique: jest.fn(),
      update: jest.fn().mockResolvedValue({}),
    },
    sport: {
      findFirst: jest.fn().mockResolvedValue(null),
      create: jest.fn().mockRejectedValue(new Error('fail')),
    },
    academySport: {
      findUnique: jest.fn(),
      findFirst: jest.fn().mockResolvedValue(null),
    },
    academyMembership: {
      findFirst: jest.fn(),
      create: jest.fn(),
      findMany: jest.fn(),
      findUnique: jest.fn(),
      update: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AcademyMembershipService,
        { provide: PrismaService, useValue: mockPrismaService },
        { provide: NotificationsService, useValue: mockNotificationsService },
        { provide: WalletService, useValue: mockWalletService },
      ],
    }).compile();

    service = module.get<AcademyMembershipService>(AcademyMembershipService);
    jest.clearAllMocks();
  });

  describe('joinAcademy', () => {
    it('should throw NotFoundException if academy is not found', async () => {
      mockPrismaService.academy.findUnique.mockResolvedValueOnce(null);

      await expect(
        service.joinAcademy('ac-1', 'user-1', { sportId: 'sport-1' }),
      ).rejects.toThrow(NotFoundException);
    });

    it('should throw BadRequestException if target sport is not found', async () => {
      mockPrismaService.academy.findUnique.mockResolvedValueOnce({
        id: 'ac-1',
        isActive: true,
        verificationStatus: 'VERIFIED',
        isVerified: true,
      });
      mockPrismaService.sport.findFirst.mockResolvedValueOnce(null);
      mockPrismaService.academySport.findFirst.mockResolvedValueOnce(null);

      await expect(
        service.joinAcademy('ac-1', 'user-1', { sportId: 'sport-1' }),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
