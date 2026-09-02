import { Test, TestingModule } from '@nestjs/testing';
import { SportsService } from '../src/sports/sports.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException } from '@nestjs/common';

describe('SportsService', () => {
  let service: SportsService;

  const mockPrismaService = {
    sport: {
      findMany: jest.fn(),
      findFirst: jest.fn(),
      findUnique: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
      count: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        SportsService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<SportsService>(SportsService);
    jest.clearAllMocks();
  });

  describe('findAll', () => {
    it('should return active sports with pagination meta', async () => {
      mockPrismaService.sport.findMany.mockResolvedValueOnce([
        { id: '1', name: 'Cricket', slug: 'cricket', isActive: true },
      ]);
      mockPrismaService.sport.count.mockResolvedValueOnce(1);

      const result = await service.findAll(undefined, true, 1, 20);
      expect(result.data).toHaveLength(1);
      expect(result.data[0].name).toBe('Cricket');
      expect(result.meta.total).toBe(1);
    });
  });

  describe('create', () => {
    it('should throw BadRequestException if sport name already exists', async () => {
      mockPrismaService.sport.findUnique.mockResolvedValueOnce({ id: '1', name: 'Cricket' });

      await expect(
        service.create({ name: 'Cricket', slug: 'cricket' }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should create new sport if name and slug are unique', async () => {
      mockPrismaService.sport.findUnique
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce(null);
      mockPrismaService.sport.create.mockResolvedValueOnce({
        id: '2',
        name: 'Tennis',
        slug: 'tennis',
      });

      const result = await service.create({ name: 'Tennis', slug: 'tennis' });
      expect(result.name).toBe('Tennis');
    });
  });
});
