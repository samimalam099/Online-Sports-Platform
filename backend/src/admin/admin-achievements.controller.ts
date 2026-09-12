import { Controller, Get, Post, Body, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { AchievementsService } from '../achievements/achievements.service';

@Controller('admin/achievements')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminAchievementsController {
  constructor(private readonly achievementsService: AchievementsService) {}

  @Get()
  async getAchievements(@Query('sportId') sportId?: string, @Query('criteriaType') criteriaType?: string) {
    const achievements = await this.achievementsService.findAll(sportId, criteriaType);
    return { data: achievements };
  }

  @Post()
  async createAchievement(@Body() dto: any) {
    const achievement = await this.achievementsService.create(dto);
    return { data: achievement };
  }
}
