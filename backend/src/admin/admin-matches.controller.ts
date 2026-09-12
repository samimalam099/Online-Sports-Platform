import { Controller, Get, Param, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { MatchesService } from '../matches/matches.service';

@Controller('admin/matches')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminMatchesController {
  constructor(private readonly matchesService: MatchesService) {}

  @Get()
  async getMatches(@Query() filter: any) {
    const res = await this.matchesService.findAll(filter);
    return { data: res };
  }

  @Get(':id')
  async getMatchById(@Param('id') id: string) {
    const match = await this.matchesService.findOne(id);
    return { data: match };
  }
}
