import { UnauthorizedException } from '@nestjs/common';
import { Role } from '@prisma/client';
import { AuthService } from './auth.service';
import { PrismaService } from '../prisma/prisma.service';

describe('AuthService Google login', () => {
  const user = {
    id: 'user-id',
    email: 'verified@example.com',
    name: 'Verified User',
    role: Role.PLAYER,
    isActive: true,
    isVerified: true,
    createdAt: new Date(),
    updatedAt: new Date(),
  };
  let prisma: {
    user: { findFirst: jest.Mock };
    refreshSession: { deleteMany: jest.Mock; create: jest.Mock };
  };
  let service: AuthService;
  let fetchMock: jest.SpyInstance;

  beforeEach(() => {
    prisma = {
      user: { findFirst: jest.fn().mockResolvedValue(user) },
      refreshSession: {
        deleteMany: jest.fn().mockResolvedValue({ count: 0 }),
        create: jest.fn().mockResolvedValue({}),
      },
    };
    const configService = {
      get: jest.fn((key: string) => ({
        GOOGLE_OAUTH_CLIENT_ID: 'google-client-id',
        JWT_ACCESS_SECRET: 'access-secret',
        JWT_REFRESH_SECRET: 'refresh-secret',
      }[key])),
    };
    const jwtService = { sign: jest.fn().mockReturnValue('signed-token') };
    service = new AuthService(
      prisma as unknown as PrismaService,
      jwtService as any,
      configService as any,
      {} as any,
    );
    fetchMock = jest.spyOn(globalThis, 'fetch');
  });

  afterEach(() => {
    fetchMock.mockRestore();
  });

  it('uses the verified Google email, not the submitted email', async () => {
    fetchMock.mockResolvedValue({
      ok: true,
      json: async () => ({
        aud: 'google-client-id',
        iss: 'https://accounts.google.com',
        exp: String(Math.floor(Date.now() / 1000) + 60),
        email: 'verified@example.com',
        email_verified: 'true',
        sub: 'google-user-id',
      }),
    } as Response);

    await service.googleLogin({
      email: 'unverified@example.com',
      idToken: 'provider-issued-token',
    });

    expect(prisma.user.findFirst).toHaveBeenCalledWith(
      expect.objectContaining({ where: { email: 'verified@example.com' } }),
    );
  });

  it('rejects a token issued for a different client', async () => {
    fetchMock.mockResolvedValue({
      ok: true,
      json: async () => ({
        aud: 'different-client',
        iss: 'https://accounts.google.com',
        exp: String(Math.floor(Date.now() / 1000) + 60),
        email: 'verified@example.com',
        email_verified: 'true',
        sub: 'google-user-id',
      }),
    } as Response);

    await expect(
      service.googleLogin({ email: 'verified@example.com', idToken: 'provider-issued-token' }),
    ).rejects.toBeInstanceOf(UnauthorizedException);
    expect(prisma.user.findFirst).not.toHaveBeenCalled();
  });

  it('accepts GOOGLE_WEB_CLIENT_ID when GOOGLE_OAUTH_CLIENT_ID is unset', async () => {
    const webConfigService = {
      get: jest.fn((key: string) => ({
        GOOGLE_WEB_CLIENT_ID: 'web-client-id',
        JWT_ACCESS_SECRET: 'access-secret',
        JWT_REFRESH_SECRET: 'refresh-secret',
      }[key])),
    };
    const webService = new AuthService(
      prisma as unknown as PrismaService,
      { sign: jest.fn().mockReturnValue('signed-token') } as any,
      webConfigService as any,
      {} as any,
    );

    fetchMock.mockResolvedValue({
      ok: true,
      json: async () => ({
        aud: 'web-client-id',
        iss: 'https://accounts.google.com',
        exp: String(Math.floor(Date.now() / 1000) + 60),
        email: 'verified@example.com',
        email_verified: 'true',
        sub: 'google-user-id',
      }),
    } as Response);

    const res = await webService.googleLogin({
      email: 'verified@example.com',
      idToken: 'provider-issued-token',
    });

    expect(res.user.email).toBe('verified@example.com');
  });
});
