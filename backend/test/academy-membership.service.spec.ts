import { Test, TestingModule } from '@nestjs/testing';
import { AcademyMembershipService } from '../src/academies/academy-membership.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException, NotFoundException } from '@nestjs/common';

import { NotificationsService } from '../src/notifications/notifications.service';

describe('AcademyMembershipService', () => {
  let service: AcademyMembershipService;

  const mockNotificationsService = {
    createNotification: jest.fn().mockResolvedValue({}),
  };

  const mockPrismaService = {
    playerProfile: {
      findUnique: jest.fn(),
    },
    academy: {
      findUnique: jest.fn(),
    },
    academySport: {
      findUnique: jest.fn(),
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
      ],
    }).compile();

    service = module.get<AcademyMembershipService>(AcademyMembershipService);
    jest.clearAllMocks();
  });

  describe('joinAcademy', () => {
    it('should throw error if player profile is not found', async () => {
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce(null);

      await expect(
        service.joinAcademy('ac-1', 'user-1', { sportId: 'sport-1' }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw error if academy is unverified', async () => {
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce({ id: 'player-1' });
      mockPrismaService.academy.findUnique.mockResolvedValueOnce({
        id: 'ac-1',
        isActive: true,
        verificationStatus: 'PENDING',
      });

      await expect(
        service.joinAcademy('ac-1', 'user-1', { sportId: 'sport-1' }),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
