import { ScoringService, CreateScoringEventDto } from './scoring.service';
import { OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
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
import { MatchesService } from './matches.service';
import { CreateMatchDto } from './dto/create-match.dto';
import { UpdateMatchDto } from './dto/update-match.dto';
import { SelectPlayerDto } from './dto/select-player.dto';
import { AssignCaptainDto } from './dto/assign-captain.dto';
import { UpdateMatchScoreDto } from './dto/update-match-score.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Matches')
@Controller('matches')
export class MatchesController {
  constructor(private readonly matchesService: MatchesService, private readonly scoringService: ScoringService) {}

  @Get()
  @ApiOperation({ summary: 'List matches with search and filtering' })
  @ApiQuery({ name: 'sportId', required: false })
  @ApiQuery({ name: 'city', required: false })
  @ApiQuery({ name: 'status', required: false })
  @ApiQuery({ name: 'matchType', required: false })
  @ApiQuery({ name: 'search', required: false })
  @ApiQuery({ name: 'page', required: false })
  @ApiQuery({ name: 'limit', required: false })
  async findAll(
    @Query('sportId') sportId?: string,
    @Query('city') city?: string,
    @Query('status') status?: string,
    @Query('matchType') matchType?: string,
    @Query('search') search?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const pageNum = parseInt(page, 10) || 1;
    const limitNum = parseInt(limit, 10) || 20;

    const result = await this.matchesService.findAll(
      sportId,
      city,
      status,
      matchType,
      search,
      pageNum,
      limitNum,
    );

    return {
      data: result.data,
      meta: result.meta,
    };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get match details by ID' })
  async findOne(@Param('id') id: string) {
    const match = await this.matchesService.findOne(id);
    return { data: match };
  }

  @Get(':id/player-performances')
  @ApiOperation({ summary: 'Get official player performance records for a specific match' })
  async getPlayerPerformances(@Param('id') matchId: string) {
    const result = await this.matchesService.getMatchPlayerPerformances(matchId);
    return { data: result };
  }


  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Create new match (ORGANIZER & ADMIN)' })
  async create(@CurrentUser('id') userId: string, @Body() dto: CreateMatchDto) {
    const match = await this.matchesService.create(userId, dto);
    return {
      message: 'Match created successfully',
      data: match,
    };
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Update match details (ORGANIZER & ADMIN)' })
  async update(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: UpdateMatchDto,
  ) {
    const match = await this.matchesService.update(id, userId, role, dto);
    return {
      message: 'Match updated successfully',
      data: match,
    };
  }

  @Post(':matchId/register')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.PLAYER)
  @ApiOperation({ summary: 'Register current player for a match (PLAYER only)' })
  async registerPlayer(
    @Param('matchId') matchId: string,
    @CurrentUser('id') userId: string,
  ) {
    const reg = await this.matchesService.registerPlayer(matchId, userId);
    return {
      message: 'Registered for match successfully',
      data: reg,
    };
  }

  @Delete(':matchId/register')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.PLAYER)
  @ApiOperation({ summary: 'Cancel current player registration for a match (PLAYER only)' })
  async cancelRegistration(
    @Param('matchId') matchId: string,
    @CurrentUser('id') userId: string,
  ) {
    const reg = await this.matchesService.cancelRegistration(matchId, userId);
    return {
      message: 'Match registration cancelled successfully',
      data: reg,
    };
  }

  @Get(':matchId/registrations')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'List match registrations (ORGANIZER & ADMIN)' })
  async getRegistrations(@Param('matchId') matchId: string) {
    const registrations = await this.matchesService.getRegistrations(matchId);
    return { data: registrations };
  }

  @Patch(':matchId/registrations/:registrationId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Approve or reject match registration (ORGANIZER & ADMIN)' })
  async updateRegistrationStatus(
    @Param('matchId') matchId: string,
    @Param('registrationId') registrationId: string,
    @Body('status') status: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const reg = await this.matchesService.updateRegistrationStatus(
      matchId,
      registrationId,
      status,
      userId,
      role,
    );
    return {
      message: `Registration status updated to ${status}`,
      data: reg,
    };
  }

  @Post(':matchId/teams')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Assign team to match (ORGANIZER & ADMIN)' })
  async addTeamToMatch(
    @Param('matchId') matchId: string,
    @Body('teamId') teamId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const team = await this.matchesService.addTeamToMatch(
      matchId,
      teamId,
      userId,
      role,
    );
    return {
      message: 'Team assigned to match successfully',
      data: team,
    };
  }

  @Get(':matchId/teams')
  @ApiOperation({ summary: 'Get assigned teams for match' })
  async getMatchTeams(@Param('matchId') matchId: string) {
    const teams = await this.matchesService.getMatchTeams(matchId);
    return { data: teams };
  }

  @Post(':matchId/players')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Select player for match lineup (Enforces Approved Registration)' })
  async selectPlayer(
    @Param('matchId') matchId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: SelectPlayerDto,
  ) {
    const selection = await this.matchesService.selectPlayerForMatch(
      matchId,
      dto,
      userId,
      role,
    );
    return {
      message: 'Player selected for match lineup successfully',
      data: selection,
    };
  }

  @Patch(':matchId/teams/:teamId/captain')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Assign Captain or Vice Captain for match team lineup' })
  async assignCaptain(
    @Param('matchId') matchId: string,
    @Param('teamId') teamId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: AssignCaptainDto,
  ) {
    const captain = await this.matchesService.assignCaptainOrViceCaptain(
      matchId,
      teamId,
      dto,
      userId,
      role,
    );
    return {
      message: `${dto.role} assigned successfully`,
      data: captain,
    };
  }

  @Patch(':id/score')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Update match score, result, and status (ORGANIZER & ADMIN)' })
  async updateScore(
    @Param('id') matchId: string,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') currentRole: Role | undefined,
    @Body() dto: UpdateMatchScoreDto,
  ) {
    const userId = currentUserId || 'system-organizer';
    const role = currentRole || Role.ORGANIZER;
    const match = await this.matchesService.updateMatchScoreAndResult(
      matchId,
      dto,
      userId,
      role,
    );
    return {
      message: 'Match score and result updated successfully',
      data: match,
    };
  }

  @Get(':matchId/live-score')
  @ApiOperation({ summary: 'Get current live score and scorecard for match' })
  async getLiveScore(@Param('matchId') matchId: string) {
    const data = await this.scoringService.getLiveScorecard(matchId);
    return { data };
  }

  @Get(':matchId/scorecard')
  @ApiOperation({ summary: 'Get complete match scorecard' })
  async getScorecard(@Param('matchId') matchId: string) {
    const data = await this.scoringService.getLiveScorecard(matchId);
    return { data };
  }

  @Get(':matchId/events')
  @ApiOperation({ summary: 'Get ball-by-ball / event history for match' })
  async getMatchEvents(@Param('matchId') matchId: string) {
    const data = await this.scoringService.getMatchEvents(matchId);
    return { data };
  }

  @Post(':matchId/events')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Create new live scoring event (ORGANIZER & ADMIN)' })
  async createScoringEvent(
    @Param('matchId') matchId: string,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') currentRole: Role | undefined,
    @Body() dto: CreateScoringEventDto,
  ) {
    const userId = currentUserId || 'system-organizer';
    const role = currentRole || Role.ORGANIZER;
    return this.scoringService.createScoringEvent(matchId, userId, role, dto);
  }

  @Post(':matchId/events/:eventId/undo')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Undo / reverse a scoring event (ORGANIZER & ADMIN)' })
  async undoScoringEvent(
    @Param('matchId') matchId: string,
    @Param('eventId') eventId: string,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') currentRole: Role | undefined,
  ) {
    const userId = currentUserId || 'system-organizer';
    const role = currentRole || Role.ORGANIZER;
    return this.scoringService.undoScoringEvent(matchId, eventId, userId, role);
  }

  @Post(':matchId/active-players')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Update active players (ORGANIZER & ADMIN)' })
  async updateActivePlayers(
    @Param('matchId') matchId: string,
    @Body() body: { strikerId?: string; nonStrikerId?: string; bowlerId?: string; innings?: string; battingTeamId?: string; bowlingTeamId?: string; maxOvers?: number },
    @CurrentUser('id') userId: string,
    @CurrentUser('role') userRole: Role,
  ) {
    const data = await this.scoringService.updateActivePlayers(matchId, body, userId, userRole);
    return { data };
  }

  @Get(':matchId/statistics')
  @ApiOperation({ summary: 'Get match statistics' })
  async getMatchStatistics(@Param('matchId') matchId: string) {
    const data = await this.scoringService.getLiveScorecard(matchId);
    return { data: data.playerStats };
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Delete match (ORGANIZER & ADMIN)' })
  async remove(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') userRole: Role,
  ) {
    await this.matchesService.remove(id, userId, userRole);
    return { message: 'Match deleted successfully' };
  }
}
