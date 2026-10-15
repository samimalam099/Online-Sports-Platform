import {
  Controller,
  Get,
  Patch,
  Body,
  UseGuards,
} from '@nestjs/common';
import { UsersService } from './users.service';
import { UpdateUserDto } from './dto/update-user.dto';
import { UpdateOnboardingDto } from './dto/update-onboarding.dto';
import { ChangePasswordDto } from './dto/change-password.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@UseGuards(JwtAuthGuard)
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  async getProfile(@CurrentUser('id') userId: string) {
    const profile = await this.usersService.getProfile(userId);
    return {
      data: profile,
    };
  }

  @Patch('me')
  async updateProfile(
    @CurrentUser('id') userId: string,
    @Body() dto: UpdateUserDto,
  ) {
    const updatedProfile = await this.usersService.updateProfile(userId, dto);
    return {
      message: 'Profile updated successfully',
      data: updatedProfile,
    };
  }

  @Get('me/onboarding')
  async getOnboardingStatus(@CurrentUser('id') userId: string) {
    const status = await this.usersService.getOnboardingStatus(userId);
    return {
      data: status,
    };
  }

  @Patch('me/onboarding')
  async updateOnboardingStatus(
    @CurrentUser('id') userId: string,
    @Body() dto: UpdateOnboardingDto,
  ) {
    const result = await this.usersService.updateOnboardingStatus(userId, dto);
    return {
      message: 'Onboarding preferences updated successfully',
      data: result,
    };
  }

  @Patch('me/password')
  async changePassword(
    @CurrentUser('id') userId: string,
    @Body() dto: ChangePasswordDto,
  ) {
    const result = await this.usersService.changePassword(userId, dto);
    return {
      message: result.message,
    };
  }
}
