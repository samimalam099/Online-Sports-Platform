import { Controller, Get, Patch, Delete, Param, Query, Body, UseGuards } from '@nestjs/common';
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
  async getMatches(
    @Query('sportId') sportId?: string,
    @Query('city') city?: string,
    @Query('status') status?: string,
    @Query('matchType') matchType?: string,
    @Query('search') search?: string,
    @Query('page') pageStr?: string,
    @Query('limit') limitStr?: string,
  ) {
    const page = pageStr ? parseInt(pageStr, 10) : 1;
    const limit = limitStr ? parseInt(limitStr, 10) : 20;
    const res = await this.matchesService.findAll(
      sportId,
      city,
      status,
      matchType,
      search,
      page,
      limit,
    );
    return { data: res.data, meta: res.meta };
  }

  @Get(':id')
  async getMatchById(@Param('id') id: string) {
    const match = await this.matchesService.findOne(id);
    return { data: match };
  }

  @Patch(':id/status')
  async updateMatchStatus(
    @Param('id') id: string,
    @Body('status') status: string,
  ) {
    const match = await this.matchesService.updateStatus(id, status);
    return { message: `Match status updated to ${status}`, data: match };
  }

  @Patch(':id')
  async updateMatch(
    @Param('id') id: string,
    @Body() dto: any,
  ) {
    const status = dto.status || dto;
    if (typeof status === 'string') {
      const match = await this.matchesService.updateStatus(id, status);
      return { message: 'Match status updated successfully', data: match };
    }
    const match = await this.matchesService.updateStatus(id, dto.status);
    return { message: 'Match updated successfully', data: match };
  }

  @Delete(':id')
  async deleteMatch(@Param('id') id: string) {
    await this.matchesService.remove(id);
    return { message: 'Match deleted successfully' };
  }
}
