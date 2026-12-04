import { Test, TestingModule } from '@nestjs/testing';
import { TournamentsService } from '../src/tournaments/tournaments.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException } from '@nestjs/common';

describe('TournamentsService', () => {
  let service: TournamentsService;

  const mockPrismaService = {
    user: {
      findUnique: jest.fn().mockResolvedValue({ id: 'org-1' }),
      findFirst: jest.fn().mockResolvedValue({ id: 'org-1' }),
    },
    tournament: {
      create: jest.fn(),
      findMany: jest.fn(),
      findUnique: jest.fn(),
      findFirst: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
    },
    sport: {
      findUnique: jest.fn(),
      findFirst: jest.fn().mockResolvedValue({ id: 'sport-1' }),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        TournamentsService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<TournamentsService>(TournamentsService);
    jest.clearAllMocks();
  });

  describe('create', () => {
    it('rejects unknown sports instead of silently substituting another sport', async () => {
      mockPrismaService.sport.findFirst.mockResolvedValueOnce(null);

      await expect(
        service.create('org-1', {
          name: 'Tournament 1',
          sportId: 'missing-sport',
          startDate: '2026-11-10T10:00:00Z',
          endDate: '2026-11-15T10:00:00Z',
        }),
      ).rejects.toThrow(BadRequestException);
      expect(mockPrismaService.tournament.create).not.toHaveBeenCalled();
    });

    it('should throw BadRequestException if end date is before start date', async () => {
      mockPrismaService.sport.findFirst.mockResolvedValueOnce({ id: 'sport-1' });
      mockPrismaService.tournament.findUnique.mockResolvedValueOnce(null);

      await expect(
        service.create('org-1', {
          name: 'Tournament 1',
          slug: 't-1',
          sportId: 'sport-1',
          startDate: '2026-11-10T10:00:00Z',
          endDate: '2026-11-05T10:00:00Z',
        }),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
