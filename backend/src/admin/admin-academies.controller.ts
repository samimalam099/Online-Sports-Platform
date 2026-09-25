import { Controller, Get, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role, VerificationStatus } from '@prisma/client';
import { AcademiesService } from '../academies/academies.service';

@Controller('admin/academies')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminAcademiesController {
  constructor(private readonly academiesService: AcademiesService) {}

  @Get()
  async getAcademies(@Query() filter: any) {
    const res = await this.academiesService.findAll({
      ...filter,
      includeUnverified: filter?.verified ? filter.verified : 'true',
    });
    return { data: res };
  }

  @Get(':id')
  async getAcademyById(@Param('id') id: string) {
    const academy = await this.academiesService.findOne(id);
    return { data: academy };
  }

  @Patch(':id/verify')
  async updateVerification(
    @Param('id') id: string,
    @Body('status') status: 'APPROVED' | 'VERIFIED' | 'REJECTED',
  ) {
    const academy = await this.academiesService.updateVerificationStatus(id, status);
    return { data: academy };
  }
}
