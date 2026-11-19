import { Test, TestingModule } from '@nestjs/testing';
import { FixtureService } from '../src/tournaments/fixture.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException } from '@nestjs/common';
import { Role } from '@prisma/client';

describe('FixtureService', () => {
  let service: FixtureService;

  const mockPrismaService: any = {
    tournament: {
      findUnique: jest.fn(),
      update: jest.fn(),
    },
    tournamentRegistration: {
      findMany: jest.fn().mockResolvedValue([]),
    },
    match: {
      count: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
      findMany: jest.fn(),
    },
    matchTeam: {
      createMany: jest.fn(),
    },
    tournamentGroup: {
      create: jest.fn(),
    },
    tournamentGroupTeam: {
      createMany: jest.fn(),
    },
    $transaction: jest.fn((cb: any) => cb(mockPrismaService)),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        FixtureService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<FixtureService>(FixtureService);
    jest.clearAllMocks();
  });

  describe('generateFixtures', () => {
    it('should throw BadRequestException if fewer than 2 approved teams', async () => {
      mockPrismaService.tournament.findUnique.mockResolvedValueOnce({
        id: 't-1',
        organizerId: 'org-1',
        registrations: [{ id: 'reg-1' }],
      });

      await expect(
        service.generateFixtures('t-1', 'org-1', Role.ORGANIZER),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
