import { Controller, Get, Delete, Param, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { TournamentsService } from '../tournaments/tournaments.service';

@Controller('admin/tournaments')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminTournamentsController {
  constructor(private readonly tournamentsService: TournamentsService) {}

  @Get()
  async getTournaments(
    @Query('sportId') sportId?: string,
    @Query('city') city?: string,
    @Query('status') status?: string,
    @Query('format') format?: string,
    @Query('search') search?: string,
    @Query('page') pageStr?: string,
    @Query('limit') limitStr?: string,
  ) {
    const page = pageStr ? parseInt(pageStr, 10) : 1;
    const limit = limitStr ? parseInt(limitStr, 10) : 20;
    const res = await this.tournamentsService.findAll(
      sportId,
      city,
      status,
      format,
      search,
      page,
      limit,
    );
    return { data: res.data, meta: res.meta };
  }

  @Get(':id')
  async getTournamentById(@Param('id') id: string) {
    const tournament = await this.tournamentsService.findOne(id);
    return { data: tournament };
  }

  @Delete(':id')
  async deleteTournament(@Param('id') id: string) {
    const tournament = await this.tournamentsService.remove(id, 'system-admin', Role.ADMIN);
    return {
      message: 'Tournament deleted successfully',
      data: tournament,
    };
  }
}
