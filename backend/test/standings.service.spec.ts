import { Test, TestingModule } from '@nestjs/testing';
import { StandingsService } from '../src/tournaments/standings.service';
import { PrismaService } from '../src/prisma/prisma.service';

describe('StandingsService', () => {
  let service: StandingsService;

  const mockPrismaService = {
    tournament: {
      findUnique: jest.fn(),
    },
    tournamentRegistration: {
      findMany: jest.fn(),
    },
    tournamentGroupTeam: {
      findMany: jest.fn(),
    },
    match: {
      findMany: jest.fn(),
    },
    standingAdjustment: {
      findMany: jest.fn().mockResolvedValue([]),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        StandingsService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<StandingsService>(StandingsService);
    jest.clearAllMocks();
  });

  describe('getStandings', () => {
    it('should compute standings correctly for completed matches', async () => {
      mockPrismaService.tournament.findUnique.mockResolvedValueOnce({
        id: 't-1',
        sport: { name: 'Football', slug: 'football' },
      });
      mockPrismaService.tournamentRegistration.findMany.mockResolvedValueOnce([
        { team: { id: 'team-1', name: 'Team Alpha' } },
        { team: { id: 'team-2', name: 'Team Beta' } },
      ]);

      mockPrismaService.match.findMany.mockResolvedValueOnce([
        {
          id: 'm-1',
          status: 'COMPLETED',
          matchTeams: [
            { teamId: 'team-1', score: '3' },
            { teamId: 'team-2', score: '1' },
          ],
        },
      ]);

      const standings = await service.getStandings('t-1');
      expect(standings[0].teamId).toBe('team-1');
      expect(standings[0].points).toBe(3);
      expect(standings[0].won).toBe(1);
      expect(standings[1].teamId).toBe('team-2');
      expect(standings[1].points).toBe(0);
      expect(standings[1].lost).toBe(1);
    });
  });
});
