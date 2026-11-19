import { Test, TestingModule } from '@nestjs/testing';
import { CoachesService } from '../src/coaches/coaches.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { NotFoundException } from '@nestjs/common';

describe('CoachesService', () => {
  let service: CoachesService;

  const mockPrismaService = {
    coachProfile: {
      findMany: jest.fn(),
      findFirst: jest.fn(),
      findUnique: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
    },
    coachAvailability: {
      findMany: jest.fn(),
      findFirst: jest.fn(),
      create: jest.fn(),
      delete: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        CoachesService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<CoachesService>(CoachesService);
    jest.clearAllMocks();
  });

    describe('findOne', () => {
    it('should throw NotFoundException if coach profile does not exist', async () => {
      mockPrismaService.coachProfile.findFirst.mockResolvedValueOnce(null);

      await expect(service.findOne('unknown-coach')).rejects.toThrow(NotFoundException);
    });
  });

  describe('updateProfile', () => {
    it('should update country and preserve omitted fields', async () => {
      const coach = {
        id: 'coach-profile-1',
        userId: 'coach-user-1',
        country: 'India',
      };

      mockPrismaService.coachProfile.findUnique.mockResolvedValue(coach);
      mockPrismaService.coachProfile.update.mockResolvedValue(coach);

      await service.updateProfile('coach-user-1', {
        country: 'India',
      });

      expect(mockPrismaService.coachProfile.update).toHaveBeenCalledWith({
        where: { id: 'coach-profile-1' },
        data: { country: 'India' },
      });
    });
  });
});
