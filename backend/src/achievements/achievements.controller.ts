import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { AchievementsService } from './achievements.service';
import { CreateAchievementDto } from './dto/create-achievement.dto';
import { UpdateAchievementDto } from './dto/update-achievement.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Achievements')
@Controller()
export class AchievementsController {
  constructor(private readonly achievementsService: AchievementsService) {}

  @Get('achievements')
  @ApiOperation({ summary: 'List all available achievements' })
  @ApiQuery({ name: 'sportId', required: false })
  @ApiQuery({ name: 'criteriaType', required: false })
  async findAll(
    @Query('sportId') sportId?: string,
    @Query('criteriaType') criteriaType?: string,
  ) {
    const achievements = await this.achievementsService.findAll(sportId, criteriaType);
    return { data: achievements };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.PLAYER)
  @Get('players/me/achievements')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current player claimed achievements (PLAYER only)' })
  async getMyAchievements(@CurrentUser('id') userId: string) {
    const claimed = await this.achievementsService.getPlayerAchievements(userId);
    return { data: claimed };
  }

  @Get('players/:playerId/achievements')
  @ApiOperation({ summary: 'Get player achievements by player ID' })
  async getPlayerAchievements(@Param('playerId') playerId: string) {
    const claimed = await this.achievementsService.getPlayerAchievements(playerId);
    return { data: claimed };
  }

  @Get('achievements/:id')
  @ApiOperation({ summary: 'Get achievement details by ID' })
  async findOne(@Param('id') id: string) {
    const achievement = await this.achievementsService.findOne(id);
    return { data: achievement };
  }

  @Post('achievements')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Create new achievement definition (ADMIN only)' })
  async create(@Body() dto: CreateAchievementDto) {
    const achievement = await this.achievementsService.create(dto);
    return {
      message: 'Achievement created successfully',
      data: achievement,
    };
  }

  @Patch('achievements/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update achievement definition (ADMIN only)' })
  async update(@Param('id') id: string, @Body() dto: UpdateAchievementDto) {
    const achievement = await this.achievementsService.update(id, dto);
    return {
      message: 'Achievement updated successfully',
      data: achievement,
    };
  }

  @Delete('achievements/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Deactivate achievement definition (ADMIN only)' })
  async remove(@Param('id') id: string) {
    const achievement = await this.achievementsService.remove(id);
    return {
      message: 'Achievement deactivated successfully',
      data: achievement,
    };
  }

  @Post('achievements/:achievementId/claim')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.PLAYER)
  @ApiOperation({ summary: 'Claim an achievement after backend eligibility check (PLAYER only)' })
  async claim(
    @CurrentUser('id') userId: string,
    @Param('achievementId') achievementId: string,
  ) {
    const claimed = await this.achievementsService.claimAchievement(userId, achievementId);
    return {
      message: 'Achievement claimed successfully!',
      data: claimed,
    };
  }
}
