import { Test, TestingModule } from '@nestjs/testing';
import { MatchesService } from '../src/matches/matches.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException } from '@nestjs/common';
import { NotificationsService } from '../src/notifications/notifications.service';
import { SportPerformanceService } from '../src/matches/sport-performance.service';
import { ScoringService } from '../src/matches/scoring.service';
import { Role } from '@prisma/client';

describe('MatchesService', () => {
  let service: MatchesService;

  const mockPrismaService: any = {
    match: {
      create: jest.fn(),
      findMany: jest.fn(),
      findUnique: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
    },
    sport: {
      findUnique: jest.fn(),
    },
    team: {
      findUnique: jest.fn(),
    },
    playerProfile: {
      findUnique: jest.fn(),
    },
    matchTeam: {
      findUnique: jest.fn(),
      create: jest.fn(),
      findMany: jest.fn(),
    },
    matchRegistration: {
      findUnique: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
      findMany: jest.fn(),
    },
    teamMember: {
      findUnique: jest.fn(),
    },
    matchPlayer: {
      findUnique: jest.fn(),
      upsert: jest.fn(),
      updateMany: jest.fn(),
      update: jest.fn(),
    },
    $transaction: jest.fn((cb: any) => cb(mockPrismaService)),
  };

  const mockNotificationsService = {
    createNotification: jest.fn().mockResolvedValue({}),
  };

  const mockSportPerformanceService = {
    recordMatchStatistics: jest.fn().mockResolvedValue({}),
  };

  const mockScoringService = {
    updateLiveScore: jest.fn().mockResolvedValue({}),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        MatchesService,
        { provide: PrismaService, useValue: mockPrismaService },
        { provide: NotificationsService, useValue: mockNotificationsService },
        { provide: SportPerformanceService, useValue: mockSportPerformanceService },
        { provide: ScoringService, useValue: mockScoringService },
      ],
    }).compile();

    service = module.get<MatchesService>(MatchesService);
    jest.clearAllMocks();
  });

  describe('CRITICAL RULE: selectPlayerForMatch', () => {
    it('should REJECT unregistered player selection', async () => {
      mockPrismaService.match.findUnique.mockResolvedValueOnce({
        id: 'match-1',
        organizerId: 'org-1',
      });
      mockPrismaService.matchTeam.findUnique.mockResolvedValueOnce({
        matchId: 'match-1',
        teamId: 'team-1',
      });
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce({
        id: 'player-1',
      });
      mockPrismaService.matchRegistration.findUnique.mockResolvedValueOnce(null);

      await expect(
        service.selectPlayerForMatch(
          'match-1',
          { playerId: 'player-1', teamId: 'team-1' },
          'org-1',
          Role.ORGANIZER,
        ),
      ).rejects.toThrow(BadRequestException);
    });

    it('should REJECT player selection if registration status is PENDING', async () => {
      mockPrismaService.match.findUnique.mockResolvedValueOnce({
        id: 'match-1',
        organizerId: 'org-1',
      });
      mockPrismaService.matchTeam.findUnique.mockResolvedValueOnce({
        matchId: 'match-1',
        teamId: 'team-1',
      });
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce({
        id: 'player-1',
      });
      mockPrismaService.matchRegistration.findUnique.mockResolvedValueOnce({
        id: 'reg-1',
        status: 'PENDING',
      });

      await expect(
        service.selectPlayerForMatch(
          'match-1',
          { playerId: 'player-1', teamId: 'team-1' },
          'org-1',
          Role.ORGANIZER,
        ),
      ).rejects.toThrow(BadRequestException);
    });

    it('should ALLOW player selection if registration status is APPROVED and player belongs to team', async () => {
      mockPrismaService.match.findUnique.mockResolvedValueOnce({
        id: 'match-1',
        organizerId: 'org-1',
      });
      mockPrismaService.matchTeam.findUnique.mockResolvedValueOnce({
        matchId: 'match-1',
        teamId: 'team-1',
      });
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce({
        id: 'player-1',
      });
      mockPrismaService.matchRegistration.findUnique.mockResolvedValueOnce({
        id: 'reg-1',
        status: 'APPROVED',
      });
      mockPrismaService.teamMember.findUnique.mockResolvedValueOnce({
        id: 'tm-1',
        status: 'ACTIVE',
      });

      mockPrismaService.matchPlayer.upsert.mockResolvedValueOnce({
        id: 'mp-1',
        matchId: 'match-1',
        teamId: 'team-1',
        playerId: 'player-1',
        role: 'PLAYER',
        selectionStatus: 'SELECTED',
      });

      const result = await service.selectPlayerForMatch(
        'match-1',
        { playerId: 'player-1', teamId: 'team-1' },
        'org-1',
        Role.ORGANIZER,
      );

      expect(result.selectionStatus).toBe('SELECTED');
    });
  });

  describe('assignCaptainOrViceCaptain', () => {
    it('should REJECT captain assignment if player is not selected in match lineup', async () => {
      mockPrismaService.match.findUnique.mockResolvedValueOnce({
        id: 'match-1',
        organizerId: 'org-1',
      });
      mockPrismaService.playerProfile.findUnique.mockResolvedValueOnce({
        id: 'player-1',
      });
      mockPrismaService.matchPlayer.findUnique.mockResolvedValueOnce(null);

      await expect(
        service.assignCaptainOrViceCaptain(
          'match-1',
          'team-1',
          { playerId: 'player-1', role: 'CAPTAIN' },
          'org-1',
          Role.ORGANIZER,
        ),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
