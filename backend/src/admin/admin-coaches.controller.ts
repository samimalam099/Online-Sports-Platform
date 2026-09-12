import { Controller, Get, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role, VerificationStatus } from '@prisma/client';
import { CoachesService } from '../coaches/coaches.service';

@Controller('admin/coaches')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminCoachesController {
  constructor(private readonly coachesService: CoachesService) {}

  @Get()
  async getCoaches(@Query() filter: any) {
    const res = await this.coachesService.findAll(filter);
    return { data: res };
  }

  @Get(':id')
  async getCoachById(@Param('id') id: string) {
    const coach = await this.coachesService.findOne(id);
    return { data: coach };
  }

  @Patch(':id/verify')
  async updateVerification(
    @Param('id') id: string,
    @Body('status') status: 'APPROVED' | 'VERIFIED' | 'REJECTED',
  ) {
    const coach = await this.coachesService.updateVerificationStatus(id, status);
    return { data: coach };
  }
}
