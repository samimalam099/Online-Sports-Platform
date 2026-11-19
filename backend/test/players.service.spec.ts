import { Test, TestingModule } from '@nestjs/testing';
import { NotFoundException } from '@nestjs/common';
import { PlayersService } from '../src/players/players.service';
import { PrismaService } from '../src/prisma/prisma.service';

describe('PlayersService', () => {
  let service: PlayersService;

  const mockPrismaService = {
    playerProfile: {
      findFirst: jest.fn(),
      findMany: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
      create: jest.fn(),
    },
    playerPerformanceGoal: {
      create: jest.fn(),
    },
    user: {
      findFirst: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        PlayersService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<PlayersService>(PlayersService);
    jest.clearAllMocks();
  });

  describe('getPlayerProfile', () => {
    it('should throw NotFoundException when profile does not exist', async () => {
      mockPrismaService.playerProfile.findFirst.mockResolvedValue(null);

      await expect(
        service.getPlayerProfile('unknown-user'),
      ).rejects.toThrow(NotFoundException);

      expect(mockPrismaService.user.findFirst).not.toHaveBeenCalled();
      expect(mockPrismaService.playerProfile.create).not.toHaveBeenCalled();
    });

    it('should return an existing profile without exposing contact fields', async () => {
      const profile = {
        id: 'player-1',
        userId: 'user-1',
        playerCode: 'PX-IND-123456',
        user: {
          id: 'user-1',
          name: 'Test Player',
          role: 'PLAYER',
          isActive: true,
          isVerified: true,
        },
        achievements: [],
        statistics: [],
        teamMemberships: [],
      };

      mockPrismaService.playerProfile.findFirst.mockResolvedValue(profile);

      const result = await service.getPlayerProfile('user-1');

      expect(result).toEqual(profile);

      const query = mockPrismaService.playerProfile.findFirst.mock.calls[0][0];
      expect(query.include.user.select).not.toHaveProperty('email');
      expect(query.include.user.select).not.toHaveProperty('mobile');
    });
  });

  describe('searchPlayers', () => {
    it('should not expose email or mobile in public search results', async () => {
      mockPrismaService.playerProfile.findMany.mockResolvedValue([
        {
          id: 'player-1',
          userId: 'user-1',
          playerCode: 'PX-IND-123456',
          profileImage: null,
          preferredSport: 'Cricket',
          primaryPosition: 'Batsman',
          user: {
            id: 'user-1',
            name: 'Test Player',
            role: 'PLAYER',
            isActive: true,
            isVerified: true,
          },
        },
      ]);

      const result = await service.searchPlayers('Test');

      const query = mockPrismaService.playerProfile.findMany.mock.calls[0][0];

      expect(query.include.user.select).not.toHaveProperty('email');
      expect(query.include.user.select).not.toHaveProperty('mobile');
      expect(result[0]).not.toHaveProperty('email');
      expect(result[0]).not.toHaveProperty('mobile');
    });
  });

  describe('findAll', () => {
    it('should not select private contact fields for public player listing', async () => {
      mockPrismaService.playerProfile.findMany.mockResolvedValue([]);
      mockPrismaService.playerProfile.count.mockResolvedValue(0);

      await service.findAll({} as any);

      const query = mockPrismaService.playerProfile.findMany.mock.calls[0][0];

      expect(query.include.user.select).not.toHaveProperty('email');
      expect(query.include.user.select).not.toHaveProperty('mobile');
    });
  });

  describe('createPlayerGoal', () => {
    it('should save the supplied target value without replacing it with a default', async () => {
      const profile = {
        id: 'player-1',
        playerCode: 'PX-IND-123456',
      };

      jest.spyOn(service, 'getPlayerProfile').mockResolvedValue(profile as any);

      mockPrismaService.playerPerformanceGoal.create.mockResolvedValue({
        id: 'goal-1',
      });

      await service.createPlayerGoal('user-1', {
        title: 'Score 100 runs',
        targetValue: 100,
        goalType: 'runs',
        unit: 'runs',
      });

      const createArgs =
        mockPrismaService.playerPerformanceGoal.create.mock.calls[0][0];

      expect(createArgs.data.targetValue).toBe(100);
      expect(createArgs.data.title).toBe('Score 100 runs');
      expect(createArgs.data.goalType).toBe('RUNS');
    });
  });
});
