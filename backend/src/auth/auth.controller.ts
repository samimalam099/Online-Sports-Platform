import {
  Controller,
  Post,
  Get,
  Body,
  UseGuards,
  Req,
  HttpCode,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { Request } from 'express';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { SendOtpDto } from './dto/send-otp.dto';
import { VerifyOtpDto } from './dto/verify-otp.dto';
import { GoogleLoginDto } from './dto/google-login.dto';
import { JwtAuthGuard } from './guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@Controller('auth')
export class AuthController {
  private readonly logger = new Logger(AuthController.name);

  constructor(private readonly authService: AuthService) {}

  @HttpCode(HttpStatus.OK)
  @Post('send-otp')
  async sendOtp(@Body() dto: SendOtpDto, @Req() req: Request) {
    this.logger.log(`[AUTH] Send OTP requested | IP: ${req.ip}`);
    const result = await this.authService.sendOtp(dto);
    return {
      message: 'OTP sent successfully',
      data: result,
    };
  }

  @HttpCode(HttpStatus.OK)
  @Post('verify-otp')
  async verifyOtp(@Body() dto: VerifyOtpDto, @Req() req: Request) {
    const ipAddress = req.ip;
    const userAgent = req.headers['user-agent'];
    this.logger.log(`[AUTH] Verify OTP attempted | IP: ${ipAddress}`);
    const result = await this.authService.verifyOtp(dto, ipAddress, userAgent);
    this.logger.log(`[AUTH] OTP verified successfully for user: ${result.user?.id} | Role: ${result.user?.role}`);
    return {
      message: 'OTP verified successfully',
      data: result,
    };
  }

  @Post('register')
  async register(@Body() dto: RegisterDto, @Req() req: Request) {
    const ipAddress = req.ip;
    const userAgent = req.headers['user-agent'];
    this.logger.log(`[AUTH] Register attempt: email=${dto.email}, mobile=${dto.mobile}, role=${dto.role} | IP: ${ipAddress}`);
    const result = await this.authService.register(dto, ipAddress, userAgent);
    this.logger.log(`[AUTH] User registered successfully: id=${result.user?.id}, email=${result.user?.email}, role=${result.user?.role}`);
    return {
      message: 'User registered successfully',
      data: result,
    };
  }

  @HttpCode(HttpStatus.OK)
  @Post('login')
  async login(@Body() dto: LoginDto, @Req() req: Request) {
    const ipAddress = req.ip;
    const userAgent = req.headers['user-agent'];
    this.logger.log(`[AUTH] Login attempt for identifier: ${dto.identifier} | IP: ${ipAddress}`);
    const result = await this.authService.login(dto, ipAddress, userAgent);
    this.logger.log(`[AUTH] Login successful: id=${result.user?.id}, email=${result.user?.email}, role=${result.user?.role}`);
    return {
      message: 'Login successful',
      data: result,
    };
  }

  @HttpCode(HttpStatus.OK)
  @Post('google')
  async googleLogin(@Body() dto: GoogleLoginDto, @Req() req: Request) {
    const ipAddress = req.ip;
    const userAgent = req.headers['user-agent'];
    this.logger.log(`[AUTH] Google Sign-In attempt | IP: ${ipAddress}`);
    const result = await this.authService.googleLogin(dto, ipAddress, userAgent);
    this.logger.log(`[AUTH] Google Sign-In successful: id=${result.user?.id}, role=${result.user?.role}`);
    return {
      message: 'Google login successful',
      data: result,
    };
  }

  @HttpCode(HttpStatus.OK)
  @Post('refresh')
  async refresh(@Body() dto: RefreshTokenDto, @Req() req: Request) {
    this.logger.log(`[AUTH] Refresh tokens requested | IP: ${req.ip}`);
    const result = await this.authService.refreshTokens(
      dto,
      req.ip,
      req.headers['user-agent'],
    );
    return {
      message: 'Tokens refreshed successfully',
      data: result,
    };
  }

  @HttpCode(HttpStatus.OK)
  @Post('logout')
  async logout(@Body() dto: RefreshTokenDto, @Req() req: Request) {
    this.logger.log(`[AUTH] Logout requested | IP: ${req.ip}`);
    const result = await this.authService.logout(dto.refreshToken);
    return {
      message: result.message,
    };
  }

  @UseGuards(JwtAuthGuard)
  @HttpCode(HttpStatus.OK)
  @Post('logout-all')
  async logoutAll(@CurrentUser('id') userId: string, @Req() req: Request) {
    this.logger.log(`[AUTH] Logout-all requested for userId: ${userId} | IP: ${req.ip}`);
    return await this.authService.logoutAll(userId);
  }

  @UseGuards(JwtAuthGuard)
  @Get('me')
  async getMe(@CurrentUser('id') userId: string, @Req() req: Request) {
    this.logger.log(`[AUTH] Session verification (getMe) for userId: ${userId} | IP: ${req.ip}`);
    const user = await this.authService.getMe(userId);
    return {
      data: user,
    };
  }
}
