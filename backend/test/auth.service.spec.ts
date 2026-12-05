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
      if (key === 'GOOGLE_OAUTH_CLIENT_ID') return 'web-client-id';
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
    mockConfigService.get.mockImplementation((key: string, fallback?: string) => {
      if (key === 'JWT_ACCESS_SECRET') return 'test_access_secret';
      if (key === 'JWT_REFRESH_SECRET') return 'test_refresh_secret';
      if (key === 'GOOGLE_OAUTH_CLIENT_ID') return 'web-client-id';
      return fallback;
    });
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

  describe('googleLogin', () => {
    const originalFetch = global.fetch;

    afterEach(() => {
      global.fetch = originalFetch;
    });

    it('should verify valid Google idToken and issue tokens', async () => {
      global.fetch = jest.fn().mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          email: 'player@playxera.com',
          email_verified: 'true',
          aud: 'web-client-id',
          iss: 'https://accounts.google.com',
          exp: String(Math.floor(Date.now() / 1000) + 3600),
          sub: 'google-player-id',
        }),
      } as any);

      mockPrismaService.user.findFirst.mockResolvedValueOnce({
        id: 'user-g1',
        email: 'player@playxera.com',
        role: Role.PLAYER,
        isActive: true,
      });

      const res = await service.googleLogin({
        email: 'player@playxera.com',
        idToken: 'valid.google.jwt',
      });

      expect(global.fetch).toHaveBeenCalledWith(
        expect.stringContaining('oauth2.googleapis.com/tokeninfo?id_token=valid.google.jwt'),
        expect.objectContaining({ signal: expect.anything() }),
      );
      expect(res.accessToken).toBe('mock_token');
    });

    it('should authenticate the verified token email and never look up a mismatched request email', async () => {
      global.fetch = jest.fn().mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          email: 'other@playxera.com',
          email_verified: true,
          aud: 'web-client-id',
          iss: 'https://accounts.google.com',
          exp: String(Math.floor(Date.now() / 1000) + 3600),
          sub: 'google-other-id',
        }),
      } as any);
      mockPrismaService.user.findFirst.mockResolvedValueOnce({
        id: 'other-user-id',
        email: 'other@playxera.com',
        name: 'Other User',
        role: Role.PLAYER,
        isActive: true,
      });

      const res = await service.googleLogin({
        email: 'victim@playxera.com',
        idToken: 'forged-for-other-user',
      });

      expect(mockPrismaService.user.findFirst).toHaveBeenCalledWith(
        expect.objectContaining({ where: { email: 'other@playxera.com' } }),
      );
      expect(mockPrismaService.user.findFirst).not.toHaveBeenCalledWith(
        expect.objectContaining({ where: { email: 'victim@playxera.com' } }),
      );
      expect(res.user.email).toBe('other@playxera.com');
    });

    it('should reject missing idToken when REQUIRE_GOOGLE_ID_TOKEN=true', async () => {
      mockConfigService.get.mockImplementation((key: string, fallback?: string) => {
        if (key === 'REQUIRE_GOOGLE_ID_TOKEN') return 'true';
        if (key === 'JWT_ACCESS_SECRET') return 'test_access_secret';
        if (key === 'JWT_REFRESH_SECRET') return 'test_refresh_secret';
        return fallback;
      });

      await expect(
        service.googleLogin({ email: 'victim@playxera.com' }),
      ).rejects.toThrow(UnauthorizedException);
    });

    it('should fall back to verified Google token name when dto.name is omitted', async () => {
      global.fetch = jest.fn().mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          email: 'newplayer@playxera.com',
          email_verified: true,
          name: 'Verified Google Name',
          aud: 'web-client-id',
          iss: 'https://accounts.google.com',
          exp: String(Math.floor(Date.now() / 1000) + 3600),
          sub: 'google-new-player-id',
        }),
      } as any);

      mockPrismaService.user.findFirst.mockResolvedValueOnce(null);
      mockPrismaService.user.create.mockResolvedValueOnce({ id: 'user-g2' });
      mockPrismaService.user.findUnique.mockResolvedValueOnce({
        id: 'user-g2',
        name: 'Verified Google Name',
        email: 'newplayer@playxera.com',
        role: Role.PLAYER,
        isActive: true,
      });

      const res = await service.googleLogin({
        email: 'newplayer@playxera.com',
        idToken: 'valid.google.jwt',
      });

      expect(mockPrismaService.user.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({
            name: 'Verified Google Name',
            email: 'newplayer@playxera.com',
          }),
        }),
      );
      expect(res.user.name).toBe('Verified Google Name');
    });
  });

  describe('session rotation, logoutAll & OTP lockout', () => {
    it('revokes all user sessions when a revoked refresh token is reused', async () => {
      mockPrismaService.refreshSession.findUnique.mockResolvedValueOnce({
        id: 'sess-1',
        userId: 'user-1',
        revokedAt: new Date('2026-01-01T00:00:00Z'),
        expiresAt: new Date(Date.now() + 60_000),
      });
      mockPrismaService.refreshSession.updateMany.mockResolvedValueOnce({ count: 2 });

      await expect(
        service.refreshTokens({ refreshToken: 'reused-token' }),
      ).rejects.toThrow('Refresh token reuse detected. All sessions revoked.');

      expect(mockPrismaService.refreshSession.updateMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { userId: 'user-1', revokedAt: null },
        }),
      );
    });

    it('revokes all active sessions on logoutAll', async () => {
      mockPrismaService.refreshSession.updateMany.mockResolvedValueOnce({ count: 3 });

      const res = await service.logoutAll('user-1');

      expect(res.message).toBe('Logged out from all devices');
      expect(mockPrismaService.refreshSession.updateMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { userId: 'user-1', revokedAt: null },
        }),
      );
    });

    it('locks out OTP after 5 failed verification attempts', async () => {
      await service.sendOtp({ phone: '+91 9876543210' });

      for (let i = 0; i < 4; i++) {
        await expect(
          service.verifyOtp({ phone: '9876543210', otp: '000000' }),
        ).rejects.toThrow('Invalid or expired OTP');
      }

      await expect(
        service.verifyOtp({ phone: '9876543210', otp: '000000' }),
      ).rejects.toThrow('Too many invalid OTP attempts. Please request a new OTP.');
    });
  });
});
