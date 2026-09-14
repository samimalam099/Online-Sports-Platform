import { Test, TestingModule } from '@nestjs/testing';
import { TeamsService } from '../src/teams/teams.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { Role } from '@prisma/client';

import { NotificationsService } from '../src/notifications/notifications.service';

describe('TeamsService', () => {
  let service: TeamsService;

  const mockNotificationsService = {
    createNotification: jest.fn().mockResolvedValue({}),
  };

  const mockPrismaService = {
    team: {
      create: jest.fn(),
      findMany: jest.fn(),
      findUnique: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
      delete: jest.fn(),
    },
    sport: {
      findUnique: jest.fn(),
    },
    playerProfile: {
      findUnique: jest.fn(),
    },
    teamMember: {
      findUnique: jest.fn(),
      create: jest.fn(),
      update: jest.fn(),
    },
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        TeamsService,
        { provide: PrismaService, useValue: mockPrismaService },
        { provide: NotificationsService, useValue: mockNotificationsService },
      ],
    }).compile();

    service = module.get<TeamsService>(TeamsService);
    jest.clearAllMocks();
  });

  describe('create', () => {
    it('should throw BadRequestException if sport not found', async () => {
      mockPrismaService.sport.findUnique.mockResolvedValueOnce(null);

      await expect(
        service.create('org-1', { name: 'Strikers', sportId: 'unknown-sport' }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should create team successfully', async () => {
      mockPrismaService.sport.findUnique.mockResolvedValueOnce({ id: 'sport-1' });
      mockPrismaService.team.create.mockResolvedValueOnce({
        id: 'team-1',
        name: 'Strikers',
        sportId: 'sport-1',
        organizerId: 'org-1',
      });

      const result = await service.create('org-1', { name: 'Strikers', sportId: 'sport-1' });
      expect(result.name).toBe('Strikers');
    });
  });

  describe('addMember', () => {
    it('should throw ForbiddenException if user is not team organizer', async () => {
      mockPrismaService.team.findUnique.mockResolvedValueOnce({
        id: 'team-1',
        organizerId: 'other-org',
      });

      await expect(
        service.addMember('team-1', 'user-1', Role.ORGANIZER, 'player-1'),
      ).rejects.toThrow(ForbiddenException);
    });
  });
});
