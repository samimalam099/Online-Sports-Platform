import {
  Injectable,
  BadRequestException,
  UnauthorizedException,
  Logger,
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

  private generateTokens(userId: string, email: string | null, role: Role) {
    const { accessSecret, refreshSecret } = this.getSecrets();
    const accessExpiresIn = this.configService.get<string>('JWT_ACCESS_EXPIRES_IN', '7d');
    const refreshExpiresIn = this.configService.get<string>('JWT_REFRESH_EXPIRES_IN', '30d');

    const payload = { sub: userId, email: email || '', role };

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
  ) {
    const tokenHash = this.hashToken(refreshToken);
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30); // 30 days expiration

    await this.prisma.refreshSession.deleteMany({
      where: { tokenHash },
    });

    await this.prisma.refreshSession.create({
      data: {
        userId,
        tokenHash,
        expiresAt,
        ipAddress,
        userAgent,
      },
    });
  }

  async register(dto: RegisterDto, ipAddress?: string, userAgent?: string) {
    if (!dto.email && !dto.mobile) {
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

    if (dto.email) {
      const existingEmail = await this.prisma.user.findUnique({
        where: { email: dto.email },
      });
      if (existingEmail) {
        throw new BadRequestException('User with this email already exists');
      }
    }

    if (dto.mobile) {
      const existingMobile = await this.prisma.user.findUnique({
        where: { mobile: dto.mobile },
      });
      if (existingMobile) {
        throw new BadRequestException('User with this mobile number already exists');
      }
    }

    const passwordHash = await this.hashPassword(dto.password);

    const user = await this.prisma.$transaction(async (tx) => {
      const newUser = await tx.user.create({
        data: {
          name: dto.name,
          email: dto.email || `${dto.mobile}@playxera.local`,
          mobile: dto.mobile || null,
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

    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent);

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

    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent);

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

    if (!session || session.revokedAt || session.expiresAt < new Date()) {
      throw new UnauthorizedException('Refresh token is invalid or has been revoked');
    }

    const user = await this.prisma.user.findUnique({
      where: { id: payload.sub },
    });

    if (!user || !user.isActive) {
      throw new UnauthorizedException('User account is inactive or missing');
    }

    // Revoke old session (Rotation)
    await this.prisma.refreshSession.update({
      where: { id: session.id },
      data: { revokedAt: new Date() },
    });

    // Issue new pair
    const { accessToken, refreshToken: newRefreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
    );

    // Create new refresh session
    await this.createRefreshSession(user.id, newRefreshToken, ipAddress, userAgent);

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

  private otpStore = new Map<string, { otp: string; expiresAt: number }>();

  async sendOtp(dto: { phone: string }) {
    const phone = dto.phone.trim();
    if (!phone) {
      throw new BadRequestException('Phone number is required');
    }
    const cleanDigits = phone.replace(/\D/g, '').slice(-10);
    const isReviewerPhone = cleanDigits === '9999999999' || cleanDigits === '1234567890';
    // Generate 6 digit OTP or dev/reviewer constant
    const otp = (process.env.NODE_ENV === 'development' || isReviewerPhone) ? '123456' : Math.floor(100000 + Math.random() * 900000).toString();
    this.otpStore.set(phone, {
      otp,
      expiresAt: Date.now() + 5 * 60 * 1000, // 5 minutes
    });

    return {
      success: true,
      phone,
      ...((process.env.NODE_ENV === 'development' || isReviewerPhone) ? { otp } : {}),
    };
  }

  async verifyOtp(dto: { phone: string; otp: string }, ipAddress?: string, userAgent?: string) {
    const phone = dto.phone.trim();
    const otp = dto.otp.trim();

    if (!phone || !otp) {
      throw new BadRequestException('Phone number and OTP are required');
    }

    const cleanDigits = phone.replace(/\D/g, '').slice(-10);
    const isReviewerPhone = cleanDigits === '9999999999' || cleanDigits === '1234567890';

    const stored = this.otpStore.get(phone);
    const isDev = process.env.NODE_ENV === 'development';
    const isMasterOtp = (isDev || isReviewerPhone) && otp === '123456';
    const isValidOtp = isMasterOtp || (stored && stored.otp === otp && stored.expiresAt > Date.now());

    if (!isValidOtp) {
      throw new UnauthorizedException('Invalid or expired OTP');
    }

    this.otpStore.delete(phone);

    let user = await this.prisma.user.findFirst({
      where: {
        OR: [{ mobile: phone }, { mobile: cleanDigits }, { email: `${cleanDigits}@playxera.local` }],
      },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    // Auto-provision demo account for Play Store reviewer if not yet present
    if (!user && isReviewerPhone) {
      this.logger.log(`[AUTH] Auto-provisioning Google Play reviewer account for phone: ${phone}`);
      const randomPassword = crypto.randomUUID();
      const passwordHash = await this.hashPassword(randomPassword);
      user = await this.prisma.$transaction(async (tx) => {
        const newUser = await tx.user.create({
          data: {
            name: 'Play Store Reviewer',
            email: `reviewer_${cleanDigits}@playxera.in`,
            mobile: cleanDigits,
            passwordHash,
            role: Role.PLAYER,
            isVerified: true,
            onboardingCompleted: true,
          },
        });
        await tx.playerProfile.create({
          data: {
            userId: newUser.id,
            city: 'Bangalore',
            state: 'Karnataka',
            country: 'India',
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
    }

    if (!user) {
      this.logger.warn(`[AUTH] verifyOtp: No registered account found for phone: ${phone}. Blocking dummy account creation.`);
      throw new BadRequestException('No registered account found for this mobile number. Please complete Sign-Up to create an account.');
    }

    if (!user.isActive) {
      throw new UnauthorizedException('Account is deactivated. Please contact support.');
    }

    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent);

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken,
    };
  }

  private async verifyGoogleIdToken(
    idToken: string,
    expectedEmail: string,
  ): Promise<{ email: string; name?: string; picture?: string }> {
    let response: Response;
    try {
      response = await fetch(
        `https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(idToken)}`,
      );
    } catch (err: any) {
      this.logger.error(`[AUTH] Google tokeninfo request failed: ${err?.message || err}`);
      throw new UnauthorizedException('Unable to verify Google identity token');
    }

    if (!response.ok) {
      throw new UnauthorizedException('Invalid or expired Google identity token');
    }

    const tokenInfo: any = await response.json();
    const tokenEmail = (tokenInfo?.email || '').trim().toLowerCase();
    const isVerified =
      tokenInfo?.email_verified === true || tokenInfo?.email_verified === 'true';

    if (!tokenEmail || !isVerified) {
      throw new UnauthorizedException('Google account email is not verified');
    }

    if (tokenEmail !== expectedEmail) {
      throw new UnauthorizedException('Google token email mismatch');
    }

    const allowedClientsRaw =
      this.configService.get<string>('GOOGLE_CLIENT_IDS') ||
      this.configService.get<string>('GOOGLE_WEB_CLIENT_ID') ||
      '';
    const allowedClients = allowedClientsRaw
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);

    if (allowedClients.length > 0 && !allowedClients.includes(tokenInfo?.aud)) {
      throw new UnauthorizedException('Google token audience mismatch');
    }

    return {
      email: tokenEmail,
      name: tokenInfo?.name,
      picture: tokenInfo?.picture,
    };
  }

  async googleLogin(
    dto: { email: string; name?: string; idToken?: string; photoUrl?: string },
    ipAddress?: string,
    userAgent?: string,
  ) {
    let email = (dto.email || '').trim().toLowerCase();
    if (!email) {
      throw new BadRequestException('Email is required for Google Sign-In');
    }

    const idToken = (dto.idToken || '').trim();
    const requireIdToken =
      this.configService.get<string>('REQUIRE_GOOGLE_ID_TOKEN') === 'true';

    let verifiedName: string | undefined;
    if (idToken) {
      const verified = await this.verifyGoogleIdToken(idToken, email);
      email = verified.email;
      verifiedName = verified.name;
    } else if (requireIdToken) {
      throw new UnauthorizedException('Verified Google idToken is required');
    } else {
      this.logger.warn(
        `[AUTH] Google Sign-In without idToken for "${email}". Configure client_type:3 Web Client ID & set REQUIRE_GOOGLE_ID_TOKEN=true.`,
      );
    }

    let user = await this.prisma.user.findFirst({
      where: { email },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      const name = (dto.name || verifiedName || email.split('@')[0] || 'Playxera User').trim();
      const randomPassword = crypto.randomUUID();
      const passwordHash = await this.hashPassword(randomPassword);

      this.logger.log(`[AUTH] Google Sign-In: New user detected for email "${email}". Registering real user account...`);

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
      this.logger.log(`[AUTH] Google Sign-In: New user registered: id=${user?.id}, email=${user?.email}`);
    } else {
      this.logger.log(`[AUTH] Google Sign-In: Existing user logged in: id=${user.id}, email=${user.email}, role=${user.role}`);
    }

    if (!user || !user.isActive) {
      throw new UnauthorizedException('Account is inactive or could not be found');
    }

    const { accessToken, refreshToken } = this.generateTokens(
      user.id,
      user.email,
      user.role,
    );

    await this.createRefreshSession(user.id, refreshToken, ipAddress, userAgent);

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken,
    };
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

