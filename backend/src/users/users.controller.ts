import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { UsersService } from './users.service';
import { UpdateUserDto } from './dto/update-user.dto';
import { UpdateOnboardingDto } from './dto/update-onboarding.dto';
import { ChangePasswordDto } from './dto/change-password.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('Users')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  @ApiOperation({ summary: 'Get current user profile' })
  async getProfile(@CurrentUser('id') userId: string) {
    const profile = await this.usersService.getProfile(userId);
    return {
      data: profile,
    };
  }

  @Patch('me')
  @ApiOperation({ summary: 'Update current user profile' })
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
  @ApiOperation({ summary: 'Get user onboarding status' })
  async getOnboardingStatus(@CurrentUser('id') userId: string) {
    const status = await this.usersService.getOnboardingStatus(userId);
    return {
      data: status,
    };
  }

  @Patch('me/onboarding')
  @ApiOperation({ summary: 'Update user onboarding status & preferences' })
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
  @ApiOperation({ summary: 'Change user account password' })
  async changePassword(
    @CurrentUser('id') userId: string,
    @Body() dto: ChangePasswordDto,
  ) {
    const result = await this.usersService.changePassword(userId, dto);
    return {
      message: result.message,
    };
  }

  @Get('me/follows')
  @ApiOperation({ summary: 'Get entities followed by current user' })
  async getFollows(@CurrentUser('id') userId: string) {
    const data = await this.usersService.getFollows(userId);
    return { data };
  }

  @Post('me/follows')
  @ApiOperation({ summary: 'Follow a player, team, academy, coach, or tournament' })
  async addFollow(
    @CurrentUser('id') userId: string,
    @Body() dto: { entityType: string; entityId: string },
  ) {
    const data = await this.usersService.addFollow(userId, dto.entityType, dto.entityId);
    return { message: 'Entity followed successfully', data };
  }

  @Delete('me/follows/:entityType/:entityId')
  @ApiOperation({ summary: 'Unfollow an entity' })
  async removeFollow(
    @CurrentUser('id') userId: string,
    @Param('entityType') entityType: string,
    @Param('entityId') entityId: string,
  ) {
    await this.usersService.removeFollow(userId, entityType, entityId);
    return { message: 'Entity unfollowed successfully' };
  }
}
