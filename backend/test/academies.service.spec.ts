import { Test, TestingModule } from '@nestjs/testing';
import { AcademiesService } from '../src/academies/academies.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { Role } from '@prisma/client';

describe('AcademiesService', () => {
  let service: AcademiesService;

  const mockPrismaService = {
    academy: {
      create: jest.fn(),
      findMany: jest.fn(),
      findUnique: jest.fn(),
      findFirst: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
    },
    sport: {
      findUnique: jest.fn(),
    },
    academySport: {
      findUnique: jest.fn(),
      create: jest.fn(),
      delete: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AcademiesService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<AcademiesService>(AcademiesService);
    jest.clearAllMocks();
  });

  describe('create', () => {
    it('should throw BadRequestException if academy slug already exists', async () => {
      mockPrismaService.academy.findUnique.mockResolvedValueOnce({ id: 'ac-1' });

      await expect(
        service.create('owner-1', {
          academyName: 'Apex Academy',
          slug: 'apex-academy',
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should create academy successfully', async () => {
      mockPrismaService.academy.findUnique.mockResolvedValueOnce(null);
      mockPrismaService.academy.create.mockResolvedValueOnce({
        id: 'ac-1',
        academyName: 'Apex Academy',
        slug: 'apex-academy',
        ownerId: 'owner-1',
      });

      const result = await service.create('owner-1', {
        academyName: 'Apex Academy',
        slug: 'apex-academy',
      });

      expect(result.academyName).toBe('Apex Academy');
    });
  });
});
