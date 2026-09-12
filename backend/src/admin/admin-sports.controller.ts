import { Controller, Get, Post, Param, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { SportsService } from '../sports/sports.service';

@Controller('admin/sports')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminSportsController {
  constructor(private readonly sportsService: SportsService) {}

  @Get()
  async getSports() {
    const sports = await this.sportsService.findAll();
    return { data: sports };
  }

  @Get(':id')
  async getSportById(@Param('id') id: string) {
    const sport = await this.sportsService.findOne(id);
    return { data: sport };
  }

  @Post()
  async createSport(@Body() dto: any) {
    const sport = await this.sportsService.create(dto);
    return { data: sport };
  }
}
