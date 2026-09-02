import { Test, TestingModule } from '@nestjs/testing';
import { AchievementEngineService } from '../src/achievements/achievement-engine.service';
import { PrismaService } from '../src/prisma/prisma.service';

describe('AchievementEngineService', () => {
  let service: AchievementEngineService;

  const mockPrismaService = {
    achievement: {
      findUnique: jest.fn(),
    },
    playerStatistic: {
      findMany: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AchievementEngineService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<AchievementEngineService>(AchievementEngineService);
    jest.clearAllMocks();
  });

  describe('evaluateEligibility', () => {
    it('should return eligible = false if achievement is not active', async () => {
      mockPrismaService.achievement.findUnique.mockResolvedValueOnce({
        id: 'ach-1',
        isActive: false,
      });

      const res = await service.evaluateEligibility('player-1', 'ach-1');
      expect(res.eligible).toBe(false);
    });

    it('should evaluate MATCHES_PLAYED eligibility correctly', async () => {
      mockPrismaService.achievement.findUnique.mockResolvedValueOnce({
        id: 'ach-50-matches',
        criteriaType: 'MATCHES_PLAYED',
        criteriaValue: 50,
        isActive: true,
      });

      mockPrismaService.playerStatistic.findMany.mockResolvedValueOnce([
        { matchesPlayed: 30, wins: 15, runs: 200 },
        { matchesPlayed: 25, wins: 10, runs: 100 },
      ]);

      const res = await service.evaluateEligibility('player-1', 'ach-50-matches');
      expect(res.eligible).toBe(true);
      expect(res.progress).toBe(55);
      expect(res.target).toBe(50);
    });

    it('should return eligible = false if criteria threshold is not met', async () => {
      mockPrismaService.achievement.findUnique.mockResolvedValueOnce({
        id: 'ach-100-runs',
        criteriaType: 'RUNS',
        criteriaValue: 100,
        isActive: true,
      });

      mockPrismaService.playerStatistic.findMany.mockResolvedValueOnce([
        { matchesPlayed: 5, runs: 45 },
      ]);

      const res = await service.evaluateEligibility('player-1', 'ach-100-runs');
      expect(res.eligible).toBe(false);
      expect(res.progress).toBe(45);
      expect(res.target).toBe(100);
    });
  });
});
