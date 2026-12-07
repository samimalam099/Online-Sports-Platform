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

describe('AuthService TextBee SMS OTP login', () => {
  const coachUser = {
    id: 'coach-1',
    email: 'coach@example.com',
    mobile: '9876543210',
    name: 'Coach User',
    role: Role.COACH,
    isActive: true,
    isVerified: true,
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  let prisma: {
    user: { findFirst: jest.Mock };
    otpCode: { findFirst: jest.Mock; create: jest.Mock; update: jest.Mock; delete: jest.Mock };
    refreshSession: { deleteMany: jest.Mock; create: jest.Mock };
  };
  let service: AuthService;
  let fetchMock: jest.SpyInstance;

  beforeEach(() => {
    prisma = {
      user: { findFirst: jest.fn().mockResolvedValue(coachUser) },
      otpCode: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'otp-1', attempts: 0, ...data })),
        update: jest.fn().mockResolvedValue({}),
        delete: jest.fn().mockResolvedValue({}),
      },
      refreshSession: {
        deleteMany: jest.fn().mockResolvedValue({ count: 0 }),
        create: jest.fn().mockResolvedValue({}),
      },
    };
    const configService = {
      get: jest.fn((key: string) => ({
        JWT_ACCESS_SECRET: 'access-secret',
        JWT_REFRESH_SECRET: 'refresh-secret',
        TEXTBEE_BASE_URL: 'https://sms.yantra-care.in',
        TEXTBEE_API_KEY: 'tb-key',
        TEXTBEE_DEVICE_ID: 'dev-1',
      }[key])),
    };
    service = new AuthService(
      prisma as unknown as PrismaService,
      { sign: jest.fn().mockReturnValue('signed-token') } as any,
      configService as any,
      {} as any,
    );
    fetchMock = jest.spyOn(globalThis, 'fetch').mockResolvedValue({
      ok: true,
      text: async () => '{"success":true}',
    } as Response);
  });

  afterEach(() => {
    fetchMock.mockRestore();
  });

  it('dispatches 6-digit OTP via TextBee and verifies coach/partner role login', async () => {
    const sendRes = await service.sendOtp({ phone: '+91 9876543210' });
    expect(sendRes).toEqual({ success: true, phone: '9876543210' });
    expect(fetchMock).toHaveBeenCalledWith(
      'https://sms.yantra-care.in/api/v1/gateway/devices/dev-1/send-sms',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({ 'x-api-key': 'tb-key' }),
      }),
    );

    const body = JSON.parse((fetchMock.mock.calls[0][1] as RequestInit).body as string);
    expect(body.recipients).toEqual(['+919876543210']);
    const otpMatch = (body.message as string).match(/\b(\d{6})\b/);
    expect(otpMatch).not.toBeNull();

    const createdData = prisma.otpCode.create.mock.calls[0][0].data;
    prisma.otpCode.findFirst.mockResolvedValueOnce({
      id: 'otp-1',
      attempts: 0,
      ...createdData,
    });

    const verifyRes = await service.verifyOtp({ phone: '9876543210', otp: otpMatch![1] });
    expect(verifyRes.user.role).toBe(Role.COACH);
    expect(verifyRes.accessToken).toBe('signed-token');
    expect(prisma.otpCode.update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: 'otp-1' },
        data: expect.objectContaining({ consumedAt: expect.any(Date) }),
      }),
    );
  });
});
