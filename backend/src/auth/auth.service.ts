import {
  Injectable,
  BadRequestException,
  UnauthorizedException,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../prisma/prisma.service';
import { LocationValidationService } from '../common/services/location-validation.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import * as crypto from 'crypto';

export interface UserSanitized {
  id: string;
  name: string;
  email: string;
  mobile: string | null;
  role: Role;
  isActive: boolean;
  isVerified: boolean;
  onboardingCompleted?: boolean;
  preferredSports?: any;
  createdAt: Date;
  updatedAt: Date;
  playerProfile?: any;
  organizerProfile?: any;
  coachProfile?: any;
}

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    private readonly locationValidationService: LocationValidationService,
  ) {}

  private async hashPassword(password: string): Promise<string> {
    const salt = await bcrypt.genSalt(10);
    return bcrypt.hash(password, salt);
  }

  private async comparePassword(password: string, hash: string): Promise<boolean> {
    return bcrypt.compare(password, hash);
  }

  private hashToken(token: string): string {
    return crypto.createHash('sha256').update(token).digest('hex');
  }

  private sanitizeUser(user: any): UserSanitized {
    const { passwordHash, ...sanitized } = user;
    return sanitized as UserSanitized;
  }

  private getSecrets() {
    const accessSecret = this.configService.get<string>('JWT_ACCESS_SECRET');
    const refreshSecret = this.configService.get<string>('JWT_REFRESH_SECRET');

    if (!accessSecret || !refreshSecret) {
      throw new Error(
        'FATAL CONFIGURATION ERROR: JWT_ACCESS_SECRET or JWT_REFRESH_SECRET is missing from environment.',
      );
    }

    return { accessSecret, refreshSecret };
  }

  private generateTokens(
    userId: string,
    email: string | null,
    role: Role,
    sessionId?: string,
  ) {
    const { accessSecret, refreshSecret } = this.getSecrets();
    const accessExpiresIn = this.configService.get<string>('JWT_ACCESS_EXPIRES_IN', '15m');
    const refreshExpiresIn = this.configService.get<string>('JWT_REFRESH_EXPIRES_IN', '30d');

    const payload = {
      sub: userId,
      email: email || '',
      role,
      ...(sessionId ? { sid: sessionId } : {}),
    };

    const accessToken = this.jwtService.sign(payload, {
      secret: accessSecret,
      expiresIn: accessExpiresIn as any,
    });

    const refreshToken = this.jwtService.sign(
      { sub: userId, nonce: crypto.randomBytes(16).toString('hex') },
      {
        secret: refreshSecret,
        expiresIn: refreshExpiresIn as any,
      },
    );

    return { accessToken, refreshToken };
  }

  private async createRefreshSession(
    userId: string,
    refreshToken: string,
    ipAddress?: string,
    userAgent?: string,
    sessionId?: string,
    txClient?: any,
  ) {
    const client = txClient || this.prisma;
    const tokenHash = this.hashToken(refreshToken);
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30); // 30 days expiration

    await client.refreshSession.deleteMany({
      where: { tokenHash },
    });

    return client.refreshSession.create({
      data: {
        ...(sessionId ? { id: sessionId } : {}),
        userId,
        tokenHash,
        expiresAt,
        ipAddress,
        userAgent,
      },
    });
  }

  private normalizePhone(raw?: string | null): string | null {
    if (!raw) return null;
    const digits = raw.replace(/\D/g, '');
    if (!digits) return null;
    return digits.length > 10 ? digits.slice(-10) : digits;
  }

  async register(dto: RegisterDto, ipAddress?: string, userAgent?: string) {
    const normalizedEmail = dto.email?.trim().toLowerCase() || undefined;
    const normalizedMobile = this.normalizePhone(dto.mobile);

    if (!normalizedEmail && !normalizedMobile) {
      throw new BadRequestException('Either email or mobile number must be provided');
    }

    if (dto.role === Role.ADMIN) {
      throw new BadRequestException('Public registration as ADMIN is strictly forbidden');
    }

    if (dto.state && !this.locationValidationService.isValidState(dto.state)) {
      throw new BadRequestException(`Invalid state or union territory: '${dto.state}'`);
    }

    if (dto.state && dto.city && !this.locationValidationService.isValidDistrict(dto.state, dto.city)) {
      throw new BadRequestException(`Invalid district '${dto.city}' for state '${dto.state}'`);
    }

    if (normalizedEmail) {
      const existingEmail = await this.prisma.user.findUnique({
        where: { email: normalizedEmail },
      });
      if (existingEmail) {
        throw new BadRequestException('User with this email already exists');
      }
    }

    if (normalizedMobile) {
      const existingMobile = await this.prisma.user.findUnique({
        where: { mobile: normalizedMobile },
      });
      if (existingMobile) {
        throw new BadRequestException('User with this mobile number already exists');
      }
    }

    const passwordHash = await this.hashPassword(dto.password);

    const user = await this.prisma.$transaction(async (tx) => {
      const newUser = await tx.user.create({
        data: {
          name: dto.name.trim(),
          email: normalizedEmail || `${normalizedMobile}@playxera.local`,
          mobile: normalizedMobile || null,
          passwordHash,
          role: dto.role,
        },
      });

      if (dto.role === Role.PLAYER) {
        await tx.playerProfile.create({
          data: {
            userId: newUser.id,
            city: dto.city || null,
            state: dto.state || null,
            country: dto.country || null,
          },
        });
      } else if (dto.role === Role.ORGANIZER) {
        await tx.organizerProfile.create({
          data: {
            userId: newUser.id,
            organizationName: dto.organizationName || `${dto.name} Organization`,
            city: dto.city || null,
            state: dto.state || null,
            country: dto.country || null,
            verificationStatus: 'PENDING',
          },
        });
      } else if (dto.role === Role.COACH) {
        await tx.coachProfile.create({
          data: {
            userId: newUser.id,
            specialization: dto.specialization || 'General Sports',
            city: dto.city || null,
            state: dto.state || null,
            country: dto.country || null,
            verificationStatus: 'PENDING',
          },
        });
      }

      return tx.user.findUnique({
        where: { id: newUser.id },
        include: {
          playerProfile: true,
          organizerProfile: true,
          coachProfile: true,
        },
      });
    });

    if (!user) {
      throw new BadRequestException('Failed to create user account');
    }

    const sessionId = crypto.randomUUID();
    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
      sessionId,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent, sessionId);

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken,
    };
  }

  async login(dto: LoginDto, ipAddress?: string, userAgent?: string) {
    const cleanIdentifier = (dto.identifier || '').trim();
    const cleanEmail = cleanIdentifier.toLowerCase();
    const cleanDigits = cleanIdentifier.replace(/\D/g, '').slice(-10);

    const user = await this.prisma.user.findFirst({
      where: {
        OR: [
          { email: cleanEmail },
          { email: cleanIdentifier },
          { mobile: cleanIdentifier },
          ...(cleanDigits.length === 10 ? [{ mobile: cleanDigits }] : []),
        ],
      },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      this.logger.warn(`[AUTH] Login failed: User not found for identifier "${cleanIdentifier}"`);
      throw new UnauthorizedException('Invalid credentials');
    }

    if (!user.isActive) {
      this.logger.warn(`[AUTH] Login failed: Account deactivated for user ${user.id} (${cleanIdentifier})`);
      throw new UnauthorizedException('Account is deactivated. Please contact support.');
    }

    const isPasswordValid = await this.comparePassword(
      dto.password,
      user.passwordHash,
    );

    if (!isPasswordValid) {
      this.logger.warn(`[AUTH] Login failed: Password mismatch for user ${user.id} (${cleanIdentifier})`);
      throw new UnauthorizedException('Invalid credentials');
    }

    this.logger.log(`[AUTH] User authenticated successfully: id=${user.id}, email=${user.email}, role=${user.role}`);

    const sessionId = crypto.randomUUID();
    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
      sessionId,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent, sessionId);

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken,
    };
  }

  async refreshTokens(dto: RefreshTokenDto, ipAddress?: string, userAgent?: string) {
    const { refreshSecret } = this.getSecrets();

    let payload: { sub: string };
    try {
      payload = this.jwtService.verify(dto.refreshToken, { secret: refreshSecret });
    } catch {
      throw new UnauthorizedException('Invalid or expired refresh token');
    }

    const tokenHash = this.hashToken(dto.refreshToken);

    const session = await this.prisma.refreshSession.findUnique({
      where: { tokenHash },
    });

    if (!session) {
      throw new UnauthorizedException('Refresh token is invalid or has been revoked');
    }

    // Reuse detection: if an already-revoked refresh token is presented, revoke all sessions for this user
    if (session.revokedAt) {
      await this.prisma.refreshSession.updateMany({
        where: { userId: session.userId, revokedAt: null },
        data: { revokedAt: new Date() },
      });
      throw new UnauthorizedException('Refresh token reuse detected. All sessions revoked.');
    }

    if (session.expiresAt < new Date()) {
      throw new UnauthorizedException('Refresh token is invalid or has been expired');
    }

    const user = await this.prisma.user.findUnique({
      where: { id: payload.sub },
    });

    if (!user || !user.isActive) {
      throw new UnauthorizedException('User account is inactive or missing');
    }

    // Atomic single-use rotation & replacement session creation inside a single transaction
    const newSessionId = crypto.randomUUID();
    const { accessToken, refreshToken: newRefreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
      newSessionId,
    );

    await this.prisma.$transaction(async (tx) => {
      const rotated = await tx.refreshSession.updateMany({
        where: { id: session.id, revokedAt: null },
        data: { revokedAt: new Date() },
      });
      if (rotated.count !== 1) {
        throw new UnauthorizedException('Refresh token already rotated');
      }

      await this.createRefreshSession(
        user.id,
        newRefreshToken,
        ipAddress,
        userAgent,
        newSessionId,
        tx,
      );
    });

    return {
      accessToken,
      refreshToken: newRefreshToken,
    };
  }

  async logout(refreshToken: string) {
    if (!refreshToken) {
      return { message: 'Logged out' };
    }

    const tokenHash = this.hashToken(refreshToken);

    await this.prisma.refreshSession.updateMany({
      where: { tokenHash, revokedAt: null },
      data: { revokedAt: new Date() },
    });

    return { message: 'Logged out successfully' };
  }

  async logoutAll(userId: string) {
    await this.prisma.refreshSession.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return { message: 'Logged out from all devices' };
  }

  private hashOtp(phone: string, otp: string): string {
    const secret =
      this.configService?.get<string>('JWT_ACCESS_SECRET') ||
      process.env.JWT_ACCESS_SECRET ||
      'playxera-otp-secret';
    return crypto.createHmac('sha256', secret).update(`${phone}:${otp}`).digest('hex');
  }

  private formatE164Recipient(phone10Digits: string, rawPhone?: string): string {
    const trimmed = (rawPhone ?? '').trim();
    if (trimmed.startsWith('+')) {
      const digits = trimmed.replace(/\D/g, '');
      if (digits.length >= 10) return `+${digits}`;
    }
    return `+91${phone10Digits}`;
  }

  private async sendSmsViaTextBee(recipient: string, message: string): Promise<void> {
    const baseUrl = (
      this.configService?.get<string>('TEXTBEE_BASE_URL') ||
      process.env.TEXTBEE_BASE_URL ||
      'https://sms.yantra-care.in'
    ).replace(/\/+$/, '');
    const apiKey = (
      this.configService?.get<string>('TEXTBEE_API_KEY') ||
      process.env.TEXTBEE_API_KEY ||
      ''
    ).trim();
    const deviceId = (
      this.configService?.get<string>('TEXTBEE_DEVICE_ID') ||
      process.env.TEXTBEE_DEVICE_ID ||
      ''
    ).trim();

    if (!apiKey) {
      if (process.env.NODE_ENV === 'production') {
        throw new ServiceUnavailableException('SMS OTP delivery is not configured');
      }
      this.logger.warn(
        `[AUTH] TEXTBEE_API_KEY is not set; skipping live SMS dispatch to ${recipient} in non-production mode.`,
      );
      return;
    }

    const endpoint = deviceId
      ? `${baseUrl}/api/v1/gateway/devices/${encodeURIComponent(deviceId)}/send-sms`
      : `${baseUrl}/api/v1/gateway/send-sms`;

    let res: Response;
    try {
      res = await fetch(endpoint, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
        },
        body: JSON.stringify({
          recipients: [recipient],
          message,
          ...(deviceId ? { deviceId } : {}),
        }),
        signal: AbortSignal.timeout(10000),
      });
    } catch (err) {
      this.logger.error(`[AUTH] TextBee SMS request failed: ${(err as Error).message}`);
      throw new ServiceUnavailableException('Unable to reach SMS gateway. Please try again.');
    }

    if (!res.ok) {
      const errBody = await res.text().catch(() => '');
      this.logger.error(`[AUTH] TextBee SMS error ${res.status}: ${errBody.slice(0, 200)}`);
      throw new ServiceUnavailableException('Failed to dispatch SMS OTP. Please try again.');
    }
  }

  async sendOtp(dto: { phone: string }) {
    const phone = this.normalizePhone(dto.phone);
    if (!phone || phone.length < 10) {
      throw new BadRequestException('Valid phone number is required');
    }

    const cleanDigits = phone.slice(-10);
    const user = await this.prisma.user.findFirst({
      where: {
        OR: [{ mobile: phone }, { mobile: cleanDigits }, { email: `${cleanDigits}@playxera.local` }],
      },
      select: { id: true, isActive: true },
    });
    if (!user) {
      throw new BadRequestException(
        'No registered account found for this mobile number. Please complete Sign-Up first.',
      );
    }
    if (!user.isActive) {
      throw new UnauthorizedException('Account is deactivated. Please contact support.');
    }

    const now = new Date();
    const recent = await this.prisma.otpCode.findFirst({
      where: {
        phone,
        consumedAt: null,
        resendAfter: { gt: now },
      },
      orderBy: { createdAt: 'desc' },
    });
    if (recent) {
      throw new BadRequestException('Please wait before requesting another OTP.');
    }

    const otp = crypto.randomInt(100000, 1000000).toString();
    const record = await this.prisma.otpCode.create({
      data: {
        phone,
        codeHash: this.hashOtp(phone, otp),
        expiresAt: new Date(Date.now() + 5 * 60 * 1000),
        resendAfter: new Date(Date.now() + 60 * 1000),
      },
    });

    try {
      const recipient = this.formatE164Recipient(cleanDigits, dto.phone);
      await this.sendSmsViaTextBee(
        recipient,
        `Your PlayXera login OTP is ${otp}. Valid for 5 minutes. Do not share this code.`,
      );
    } catch (err) {
      await this.prisma.otpCode.delete({ where: { id: record.id } }).catch(() => undefined);
      throw err;
    }

    return {
      success: true,
      phone,
    };
  }

  async verifyOtp(dto: { phone: string; otp: string }, ipAddress?: string, userAgent?: string) {
    const phone = this.normalizePhone(dto.phone);
    const otp = dto.otp.trim();

    if (!phone || !otp) {
      throw new BadRequestException('Phone number and OTP are required');
    }

    const record = await this.prisma.otpCode.findFirst({
      where: { phone, consumedAt: null },
      orderBy: { createdAt: 'desc' },
    });

    if (!record || record.expiresAt <= new Date()) {
      throw new UnauthorizedException('Invalid or expired OTP');
    }

    const expectedBuf = Buffer.from(record.codeHash);
    const actualBuf = Buffer.from(this.hashOtp(phone, otp));
    const matches =
      expectedBuf.length === actualBuf.length &&
      crypto.timingSafeEqual(expectedBuf, actualBuf);

    if (!matches) {
      const nextAttempts = record.attempts + 1;
      await this.prisma.otpCode.update({
        where: { id: record.id },
        data: {
          attempts: nextAttempts,
          ...(nextAttempts >= 5 ? { consumedAt: new Date() } : {}),
        },
      });
      if (nextAttempts >= 5) {
        throw new UnauthorizedException('Too many invalid OTP attempts. Please request a new OTP.');
      }
      throw new UnauthorizedException('Invalid or expired OTP');
    }

    await this.prisma.otpCode.update({
      where: { id: record.id },
      data: { consumedAt: new Date() },
    });

    const cleanDigits = phone.slice(-10);
    const user = await this.prisma.user.findFirst({
      where: {
        OR: [{ mobile: phone }, { mobile: cleanDigits }, { email: `${cleanDigits}@playxera.local` }],
      },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      this.logger.warn(`[AUTH] verifyOtp: No registered account found for phone: ${phone}. Blocking dummy account creation.`);
      throw new BadRequestException('No registered account found for this mobile number. Please complete Sign-Up to create an account.');
    }

    if (!user.isActive) {
      throw new UnauthorizedException('Account is deactivated. Please contact support.');
    }

    const sessionId = crypto.randomUUID();
    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
      sessionId,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent, sessionId);

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken,
    };
  }

  async googleLogin(
    dto: { email?: string; name?: string; idToken?: string; photoUrl?: string },
    ipAddress?: string,
    userAgent?: string,
  ) {
    const identity = await this.verifyGoogleIdToken(dto.idToken);
    const email = identity.email.toLowerCase();

    let user = await this.prisma.user.findFirst({
      where: { email },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      const name = (identity.name || dto.name || email.split('@')[0] || 'Playxera User').trim();
      const randomPassword = crypto.randomUUID();
      const passwordHash = await this.hashPassword(randomPassword);

      this.logger.log('[AUTH] Google Sign-In: registering a verified Google identity');

      user = await this.prisma.$transaction(async (tx) => {
        const newUser = await tx.user.create({
          data: {
            name,
            email,
            passwordHash,
            role: Role.PLAYER,
            isVerified: true,
            onboardingCompleted: true,
          },
        });

        await tx.playerProfile.create({
          data: {
            userId: newUser.id,
            preferredSport: 'Cricket',
          },
        });

        return tx.user.findUnique({
          where: { id: newUser.id },
          include: {
            playerProfile: true,
            organizerProfile: true,
            coachProfile: true,
          },
        });
      });
    } else {
      this.logger.log(`[AUTH] Google Sign-In: existing user logged in: id=${user.id}, role=${user.role}`);
    }

    if (!user || !user.isActive) {
      throw new UnauthorizedException('Account is inactive or could not be found');
    }

    const sessionId = crypto.randomUUID();
    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
      sessionId,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent, sessionId);

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken,
    };
  }

  private async verifyGoogleIdToken(
    idToken: string | undefined,
    expectedEmail?: string,
  ): Promise<{ email: string; name?: string }> {
    if (typeof idToken !== 'string' || !idToken.trim()) {
      throw new UnauthorizedException('A Google identity token is required');
    }
    const allowedClientIds = [
      this.configService.get<string>('GOOGLE_OAUTH_CLIENT_ID'),
      this.configService.get<string>('GOOGLE_SERVER_CLIENT_ID'),
      this.configService.get<string>('GOOGLE_WEB_CLIENT_ID'),
    ]
      .flatMap((value) => (typeof value === 'string' ? value.split(',') : []))
      .map((id) => id.trim())
      .filter((id) => id.length > 0 && !id.startsWith('your_'));

    if (allowedClientIds.length === 0) {
      throw new ServiceUnavailableException('Google Sign-In is not configured');
    }

    let response: Response;
    try {
      response = await fetch(
        `https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(idToken)}`,
        { signal: AbortSignal.timeout(5000) },
      );
    } catch {
      throw new ServiceUnavailableException('Google identity verification is temporarily unavailable');
    }
    if (!response.ok) {
      throw new UnauthorizedException('Invalid Google identity token');
    }

    let claims: {
      aud?: string;
      iss?: string;
      exp?: string;
      email?: string;
      email_verified?: string | boolean;
      name?: string;
      sub?: string;
    };
    try {
      claims = await response.json();
    } catch {
      throw new UnauthorizedException('Invalid Google identity token');
    }

    if (
      !claims.aud ||
      !allowedClientIds.includes(claims.aud) ||
      !['accounts.google.com', 'https://accounts.google.com'].includes(claims.iss || '') ||
      !(claims.email_verified === 'true' || claims.email_verified === true) ||
      !claims.email ||
      !claims.sub ||
      !Number.isFinite(Number(claims.exp)) ||
      Number(claims.exp) * 1000 <= Date.now()
    ) {
      throw new UnauthorizedException('Invalid Google identity token');
    }

    const email = claims.email.trim().toLowerCase();
    if (expectedEmail && email !== expectedEmail.trim().toLowerCase()) {
      throw new UnauthorizedException('Google token email mismatch');
    }

    return { email, name: claims.name };
  }

  async getMe(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      throw new UnauthorizedException('User not found');
    }

    return this.sanitizeUser(user);
  }
}

