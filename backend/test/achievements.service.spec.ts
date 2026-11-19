import { Test, TestingModule } from '@nestjs/testing';
import { AchievementsService } from '../src/achievements/achievements.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { AchievementEngineService } from '../src/achievements/achievement-engine.service';
import { BadRequestException } from '@nestjs/common';

import { NotificationsService } from '../src/notifications/notifications.service';

describe('AchievementsService', () => {
  let service: AchievementsService;

  const mockNotificationsService = {
    createNotification: jest.fn().mockResolvedValue({}),
  };

  const mockPrismaService = {
    achievement: {
      findMany: jest.fn(),
      findUnique: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
    },
    playerProfile: {
      findUnique: jest.fn(),
      create: jest.fn().mockResolvedValue({ id: 'player-1' }),
    },
    playerAchievement: {
      findUnique: jest.fn(),
      create: jest.fn(),
      findMany: jest.fn(),
    },
  };

  const mockEngineService = {
    evaluateEligibility: jest.fn(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AchievementsService,
        { provide: PrismaService, useValue: mockPrismaService },
        { provide: AchievementEngineService, useValue: mockEngineService },
        { provide: NotificationsService, useValue: mockNotificationsService },
      ],
    }).compile();

    service = module.get<AchievementsService>(AchievementsService);
    jest.clearAllMocks();
  });

  describe('claimAchievement', () => {
    it('should throw error if achievement is inactive', async () => {
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce({ id: 'player-1' });
      mockPrismaService.achievement.findUnique.mockResolvedValueOnce({ id: 'ach-1', isActive: false });

      await expect(
        service.claimAchievement('user-1', 'ach-1'),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw error if achievement already claimed by player', async () => {
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce({ id: 'player-1' });
      mockPrismaService.achievement.findUnique.mockResolvedValueOnce({ id: 'ach-1', name: 'Century', isActive: true });
      mockPrismaService.playerAchievement.findUnique.mockResolvedValueOnce({ id: 'pa-1' });

      await expect(
        service.claimAchievement('user-1', 'ach-1'),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
