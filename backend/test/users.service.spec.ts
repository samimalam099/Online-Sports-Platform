import { Test, TestingModule } from '@nestjs/testing';
import { UsersService } from '../src/users/users.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException, NotFoundException } from '@nestjs/common';

describe('UsersService', () => {
  let service: UsersService;

     const mockPrismaService: any = {
  user: {
    findUnique: jest.fn(),
    update: jest.fn(),
  },
  playerProfile: {
    upsert: jest.fn(),
  },
  organizerProfile: {
    upsert: jest.fn(),
  },
  coachProfile: {
    upsert: jest.fn(),
  },
  userFollow: {
    findMany: jest.fn(),
    upsert: jest.fn(),
    deleteMany: jest.fn(),
  },
};

mockPrismaService.$transaction = jest.fn(
  (callback: (tx: any) => any) => callback(mockPrismaService),
);

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        UsersService,
        {
          provide: PrismaService,
          useValue: mockPrismaService,
        },
      ],
    }).compile();

    service = module.get<UsersService>(UsersService);
    jest.clearAllMocks();
  });
      describe('organizer profile address', () => {
    it('should save address when creating organizer profile', async () => {
      const user = {
        id: 'org-1',
        name: 'Sports Club',
        email: 'org@example.com',
        mobile: null,
        role: 'ORGANIZER',
        playerProfile: null,
        organizerProfile: null,
        coachProfile: null,
      };

      mockPrismaService.user.findUnique
        .mockResolvedValueOnce(user)
        .mockResolvedValueOnce(user);

      mockPrismaService.user.update.mockResolvedValue(user);
      mockPrismaService.organizerProfile.upsert.mockResolvedValue({
        userId: 'org-1',
        address: 'Vaishali Nagar, Jaipur',
      });

      await service.updateProfile('org-1', {
        address: 'Vaishali Nagar, Jaipur',
      } as any);

      const call =
        mockPrismaService.organizerProfile.upsert.mock.calls[0][0];

      expect(call.create.address).toBe('Vaishali Nagar, Jaipur');
    });

    it('should preserve existing address when address is not supplied', async () => {
      const user = {
        id: 'org-1',
        name: 'Sports Club',
        email: 'org@example.com',
        mobile: null,
        role: 'ORGANIZER',
        playerProfile: null,
        organizerProfile: {
          address: 'Vaishali Nagar, Jaipur',
        },
        coachProfile: null,
      };

      mockPrismaService.user.findUnique
        .mockResolvedValueOnce(user)
        .mockResolvedValueOnce(user);

      mockPrismaService.user.update.mockResolvedValue(user);
      mockPrismaService.organizerProfile.upsert.mockResolvedValue(
        user.organizerProfile,
      );

      await service.updateProfile('org-1', {
        city: 'Jaipur',
      } as any);

      const call =
        mockPrismaService.organizerProfile.upsert.mock.calls[0][0];

      expect(call.update.address).toBe('Vaishali Nagar, Jaipur');
    });
  });    

describe('updateProfile', () => {
  it('should create player profile when it does not exist', async () => {
    const user = {
      id: 'user-1',
      name: 'John',
      email: 'john@example.com',
      mobile: null,
      role: 'PLAYER',
      playerProfile: null,
      organizerProfile: null,
      coachProfile: null,
    };

    mockPrismaService.user.findUnique
      .mockResolvedValueOnce(user)
      .mockResolvedValueOnce(user);

    mockPrismaService.user.update.mockResolvedValue(user);
    mockPrismaService.playerProfile.upsert.mockResolvedValue({
      userId: 'user-1',
      city: 'Jaipur',
      bio: 'Cricket player',
    });

    await service.updateProfile('user-1', {
      city: 'Jaipur',
      bio: 'Cricket player',
    } as any);

    expect(mockPrismaService.playerProfile.upsert).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { userId: 'user-1' },
        create: expect.objectContaining({
          userId: 'user-1',
          city: 'Jaipur',
          bio: 'Cricket player',
        }),
      }),
    );
  });

  it('should update only supplied fields and preserve omitted fields', async () => {
    const user = {
      id: 'user-1',
      name: 'John',
      email: 'john@example.com',
      mobile: null,
      role: 'PLAYER',
      playerProfile: {
        bio: 'Existing bio',
        city: 'Patna',
        state: 'Bihar',
      },
      organizerProfile: null,
      coachProfile: null,
    };

    mockPrismaService.user.findUnique
      .mockResolvedValueOnce(user)
      .mockResolvedValueOnce(user);

    mockPrismaService.user.update.mockResolvedValue(user);
    mockPrismaService.playerProfile.upsert.mockResolvedValue(user.playerProfile);

    await service.updateProfile('user-1', {
      city: 'Jaipur',
    } as any);

    const upsertCall =
      mockPrismaService.playerProfile.upsert.mock.calls[0][0];

    expect(upsertCall.update).toEqual({ city: 'Jaipur' });
    expect(upsertCall.update).not.toHaveProperty('bio');
    expect(upsertCall.update).not.toHaveProperty('state');
  });
 });

  describe('coach profile upsert', () => {
    it('creates a coach profile when one does not exist', async () => {
      const user = {
        id: 'coach-1', name: 'Coach One', email: 'coach@example.com',
        mobile: null, role: 'COACH', playerProfile: null,
        organizerProfile: null, coachProfile: null,
      };
      mockPrismaService.user.findUnique
        .mockResolvedValueOnce(user)
        .mockResolvedValueOnce(user);
      mockPrismaService.user.update.mockResolvedValue(user);
      mockPrismaService.coachProfile.upsert.mockResolvedValue({
        userId: 'coach-1', specialization: 'Cricket', city: 'Jaipur',
      });

      await service.updateProfile('coach-1', {
        specialization: 'Cricket', city: 'Jaipur',
      } as any);

      expect(mockPrismaService.coachProfile.upsert).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { userId: 'coach-1' },
          create: expect.objectContaining({
            userId: 'coach-1', specialization: 'Cricket', city: 'Jaipur',
          }),
        }),
      );
    });

    it('updates only supplied fields on an existing coach profile', async () => {
      const user = {
        id: 'coach-2', name: 'Coach Two', email: 'coach2@example.com',
        mobile: null, role: 'COACH', playerProfile: null,
        organizerProfile: null,
        coachProfile: { specialization: 'Football', qualification: 'Old qualification' },
      };
      mockPrismaService.user.findUnique
        .mockResolvedValueOnce(user)
        .mockResolvedValueOnce(user);
      mockPrismaService.user.update.mockResolvedValue(user);
      mockPrismaService.coachProfile.upsert.mockResolvedValue(user.coachProfile);

      await service.updateProfile('coach-2', { city: 'Jaipur' } as any);

      const call = mockPrismaService.coachProfile.upsert.mock.calls[0][0];
      expect(call.update).toEqual({ city: 'Jaipur' });
      expect(call.update).not.toHaveProperty('specialization');
      expect(call.update).not.toHaveProperty('qualification');
    });

    it('rejects creating a coach profile without specialization', async () => {
      const user = {
        id: 'coach-3', name: 'Coach Three', email: 'coach3@example.com',
        mobile: null, role: 'COACH', playerProfile: null,
        organizerProfile: null, coachProfile: null,
      };
      mockPrismaService.user.findUnique.mockResolvedValueOnce(user);

      await expect(service.updateProfile('coach-3', {} as any))
        .rejects.toThrow(BadRequestException);
      expect(mockPrismaService.coachProfile.upsert).not.toHaveBeenCalled();
    });
  });

  describe('user follows persistence', () => {
    it('fetches follows from Prisma', async () => {
      const follows = [{ id: 'f1', userId: 'user-1', entityType: 'COACH', entityId: 'coach-1', createdAt: new Date() }];
      mockPrismaService.userFollow.findMany.mockResolvedValue(follows);

      await expect(service.getFollows('user-1')).resolves.toEqual(follows);
      expect(mockPrismaService.userFollow.findMany).toHaveBeenCalledWith({
        where: { userId: 'user-1' },
        orderBy: { createdAt: 'desc' },
      });
    });

    it('adds follows using duplicate-safe Prisma upsert', async () => {
      mockPrismaService.userFollow.upsert.mockResolvedValue({});
      mockPrismaService.userFollow.findMany.mockResolvedValue([]);

      await service.addFollow('user-1', 'COACH', 'coach-1');

      expect(mockPrismaService.userFollow.upsert).toHaveBeenCalledWith({
        where: { userId_entityType_entityId: { userId: 'user-1', entityType: 'COACH', entityId: 'coach-1' } },
        create: { userId: 'user-1', entityType: 'COACH', entityId: 'coach-1' },
        update: {},
      });
    });

    it('removes follows from Prisma', async () => {
      mockPrismaService.userFollow.deleteMany.mockResolvedValue({ count: 1 });
      mockPrismaService.userFollow.findMany.mockResolvedValue([]);

      await expect(service.removeFollow('user-1', 'COACH', 'coach-1')).resolves.toEqual([]);
      expect(mockPrismaService.userFollow.deleteMany).toHaveBeenCalledWith({
        where: { userId: 'user-1', entityType: 'COACH', entityId: 'coach-1' },
      });
    });
  });

  describe('user profile retrieval', () => {
    it('fetches the authenticated user profile and excludes passwordHash', async () => {
      const user = {
        id: 'user-1',
        name: 'Player One',
        email: 'player@example.com',
        role: 'PLAYER',
        passwordHash: 'secret-hash',
        playerProfile: { id: 'profile-1' },
        organizerProfile: null,
        coachProfile: null,
      };
      mockPrismaService.user.findUnique.mockResolvedValue(user);

      const result = await service.getProfile('user-1');

      expect(mockPrismaService.user.findUnique).toHaveBeenCalledWith({
        where: { id: 'user-1' },
        include: {
          playerProfile: true,
          organizerProfile: true,
          coachProfile: true,
        },
      });
      expect(result).not.toHaveProperty('passwordHash');
      expect(result.id).toBe('user-1');
    });

    it('throws NotFoundException when the user does not exist', async () => {
      mockPrismaService.user.findUnique.mockResolvedValue(null);

      await expect(service.getProfile('missing-user'))
        .rejects.toThrow(NotFoundException);
    });
  });

});
