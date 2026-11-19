import { Test, TestingModule } from '@nestjs/testing';
import { AuthService } from '../src/auth/auth.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { BadRequestException, UnauthorizedException } from '@nestjs/common';
import { Role } from '@prisma/client';
import { LocationValidationService } from '../src/common/services/location-validation.service';

describe('AuthService', () => {
  let service: AuthService;

  const mockPrismaService: any = {
    user: {
      findUnique: jest.fn(),
      findFirst: jest.fn(),
      create: jest.fn(),
    },
    refreshSession: {
      create: jest.fn(),
      findUnique: jest.fn(),
      updateMany: jest.fn(),
      update: jest.fn(),
      deleteMany: jest.fn(),
    },
    $transaction: jest.fn(async (cb: any) => cb(mockPrismaService)),
    playerProfile: { create: jest.fn() },
    organizerProfile: { create: jest.fn() },
    coachProfile: { create: jest.fn() },
  };

  const mockJwtService = {
    sign: jest.fn(() => 'mock_token'),
    verify: jest.fn(() => ({ sub: 'user-1' })),
  };

  const mockConfigService = {
    get: jest.fn((key: string, fallback?: string) => {
      if (key === 'JWT_ACCESS_SECRET') return 'test_access_secret';
      if (key === 'JWT_REFRESH_SECRET') return 'test_refresh_secret';
      return fallback;
    }),
  };

  const mockLocationValidationService = {
    isValidState: jest.fn(() => true),
    isValidDistrict: jest.fn(() => true),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: PrismaService, useValue: mockPrismaService },
        { provide: JwtService, useValue: mockJwtService },
        { provide: ConfigService, useValue: mockConfigService },
        { provide: LocationValidationService, useValue: mockLocationValidationService },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
    jest.clearAllMocks();
  });

  describe('register', () => {
    it('should reject ADMIN registration', async () => {
      await expect(
        service.register({
          name: 'Admin Test',
          email: 'admin@test.com',
          mobile: '9876543210',
          password: 'Password123',
          role: Role.ADMIN,
        } as any),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw error if duplicate email', async () => {
      mockPrismaService.user.findUnique.mockResolvedValueOnce({ id: 'existing-id' });

      await expect(
        service.register({
          name: 'Player Test',
          email: 'duplicate@test.com',
          mobile: '9876543210',
          city: 'Jaipur',
          state: 'Rajasthan',
          password: 'Password123',
          role: Role.PLAYER,
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should throw error if duplicate mobile', async () => {
      mockPrismaService.user.findUnique
        .mockResolvedValueOnce(null) // email check
        .mockResolvedValueOnce({ id: 'existing-id' }); // mobile check

      await expect(
        service.register({
          name: 'Player Test',
          email: 'player@test.com',
          mobile: '9876543210',
          city: 'Jaipur',
          state: 'Rajasthan',
          password: 'Password123',
          role: Role.PLAYER,
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should successfully register a player and create PlayerProfile', async () => {
      mockPrismaService.user.findUnique
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce(null)
        .mockResolvedValueOnce({
          id: 'user-123',
          name: 'Samim',
          email: 'user@example.com',
          mobile: '9876543210',
          role: Role.PLAYER,
          isActive: true,
          passwordHash: 'hashed',
          playerProfile: { id: 'p-1' },
        });

      mockPrismaService.user.create.mockResolvedValueOnce({ id: 'user-123' });

      const result = await service.register({
        name: 'Samim',
        email: 'user@example.com',
        mobile: '9876543210',
        city: 'Jaipur',
        state: 'Rajasthan',
        password: 'StrongPassword123',
        role: Role.PLAYER,
      });

      expect(result.user.name).toBe('Samim');
      expect(result.accessToken).toBe('mock_token');
      expect(result.user).not.toHaveProperty('passwordHash');
    });
  });

  describe('login', () => {
    it('should throw UnauthorizedException if user not found', async () => {
      mockPrismaService.user.findFirst.mockResolvedValueOnce(null);

      await expect(
        service.login({
          identifier: 'unknown@example.com',
          password: 'Password123',
        }),
      ).rejects.toThrow(UnauthorizedException);
    });

    it('should throw UnauthorizedException if user is deactivated', async () => {
      mockPrismaService.user.findFirst.mockResolvedValueOnce({
        id: 'user-1',
        email: 'disabled@example.com',
        isActive: false,
      });

      await expect(
        service.login({
          identifier: 'disabled@example.com',
          password: 'Password123',
        }),
      ).rejects.toThrow(UnauthorizedException);
    });
  });
});
