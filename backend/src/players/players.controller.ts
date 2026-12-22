import {Controller, Get, Param, Query, UseGuards, Post, Patch, Body } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { PlayersService } from './players.service';
import { PlayerFilterDto } from './dto/player-filter.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { CreatePlayerGoalDto } from './dto/create-player-goal.dto';

@ApiTags('Players')
@Controller('players')
export class PlayersController {
  constructor(private readonly playersService: PlayersService) {}

  @Get('search')
  @ApiOperation({ summary: 'Search registered players by name, Player ID (PX-IND-xxxxxx), or mobile' })
  async searchPlayers(@Query('q') query?: string) {
    return this.playersService.searchPlayers(query);
  }

  @Get()
  @ApiOperation({ summary: 'Search and filter player directory' })
  @ApiResponse({ status: 200, description: 'Return paginated player list' })
  async findAll(@Query() filter: PlayerFilterDto) {
    const result = await this.playersService.findAll(filter);
    return {
      data: result.data,
      meta: result.meta,
    };
  }

  @UseGuards(JwtAuthGuard)
  @Patch('me')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update current player preferred sport' })
  async updateMyProfile(
    @CurrentUser('id') userId: string,
    @Body() body: { preferredSport?: string },
  ) {
    const profile = await this.playersService.updatePreferredSport(
      userId,
      body?.preferredSport ?? '',
    );
    return { data: profile };
  }

  @UseGuards(JwtAuthGuard)
  @Post('me/avatar')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Save player profile photo (base64 data URI) to backend uploads' })
  async uploadMyAvatar(
    @CurrentUser('id') userId: string,
    @Body() body: { imageBase64?: string },
  ) {
    const profile = await this.playersService.updateAvatar(
      userId,
      body?.imageBase64 ?? '',
    );
    return { data: profile };
  }

  @UseGuards(JwtAuthGuard)
  @Get('me')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current player profile with statistics, achievements, and teams' })
  async getMyProfile(@CurrentUser('id') userId: string) {
    const profile = await this.playersService.getPlayerProfile(userId);
    return { data: profile };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get player profile by player ID or user ID' })
  async getProfile(@Param('id') id: string) {
    const profile = await this.playersService.getPlayerProfile(id);
    return { data: profile };
  }

  @Get(':id/statistics')
  @ApiOperation({ summary: 'Get player statistics' })
  async getStatistics(@Param('id') id: string) {
    const stats = await this.playersService.getPlayerStatistics(id);
    return { data: stats };
  }

  @Get(':id/match-statistics')
  @ApiOperation({ summary: 'Get player match-by-match statistics' })
  async getMatchStatistics(@Param('id') id: string) {
    const stats = await this.playersService.getPlayerMatchStatistics(id);
    return { data: stats };
  }

  @Get(':id/career-statistics')
  @ApiOperation({ summary: 'Get player aggregated career statistics' })
  async getCareerStatistics(@Param('id') id: string) {
    const stats = await this.playersService.getPlayerCareerStatistics(id);
    return { data: stats };
  }

  @Get(':id/training-sessions')
  @ApiOperation({ summary: 'Get player training session attendance and history' })
  async getTrainingSessions(@Param('id') id: string) {
    const sessions = await this.playersService.getPlayerTrainingSessions(id);
    return { data: sessions };
  }

  @Get(':id/performances')
  @ApiOperation({ summary: 'Get player coach performance reviews and rating history' })
  async getPerformances(@Param('id') id: string) {
    const perfs = await this.playersService.getPlayerPerformances(id);
    return { data: perfs };
  }

  @Get(':id/training-plans')
  @ApiOperation({ summary: 'Get player assigned training goals and workout plans' })
  async getTrainingPlans(@Param('id') id: string) {
    const plans = await this.playersService.getPlayerTrainingPlans(id);
    return { data: plans };
  }
  @UseGuards(JwtAuthGuard)
  @Get('me/performance')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current player comprehensive performance profile' })
  async getMyPerformance(
    @CurrentUser('id') userId: string,
    @Query('sportId') sportId?: string,
  ) {
    const data = await this.playersService.getPerformanceOverview(userId, sportId);
    return { data };
  }

  @UseGuards(JwtAuthGuard)
  @Get('me/performance/goals')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get player active improvement goals and progress' })
  async getMyGoals(@CurrentUser('id') userId: string) {
    const data = await this.playersService.getPlayerGoals(userId);
    return { data };
  }

  @UseGuards(JwtAuthGuard)
  @Post('me/performance/goals')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create new personal improvement goal' })
  async createMyGoal(
  @CurrentUser('id') userId: string,
  @Body() dto: CreatePlayerGoalDto,
) {
  const data = await this.playersService.createPlayerGoal(userId, dto);
  return { message: 'Goal created successfully', data };
  }

  @Get(':id/performance')
  @ApiOperation({ summary: 'Get player sport-wise performance overview' })
  async getPlayerPerformance(
    @Param('id') id: string,
    @Query('sportId') sportId?: string,
  ) {
    const data = await this.playersService.getPerformanceOverview(id, sportId);
    return { data };
  }

  @Get(':id/performance/matches')
  @ApiOperation({ summary: 'Get paginated player match-by-match performance history' })
  async getPlayerMatchHistory(
    @Param('id') id: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const data = await this.playersService.getPlayerMatchHistory(id, parseInt(page, 10) || 1, parseInt(limit, 10) || 20);
    return data;
  }

  @Get(':id/public-profile')
  @ApiOperation({ summary: 'Get sanitized public player profile for sharing' })
  async getPublicProfile(@Param('id') id: string) {
    const data = await this.playersService.getPublicProfile(id);
    return { data };
  }

}
