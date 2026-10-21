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
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { CoachesService } from './coaches.service';
import { UpdateCoachDto } from './dto/update-coach.dto';
import { CoachFilterDto } from './dto/coach-filter.dto';
import { CreateCoachAvailabilityDto } from './dto/coach-availability.dto';
import { CreateCoachPricingDto } from './dto/create-coach-pricing.dto';
import { CreateCoachReviewDto } from './dto/create-coach-review.dto';
import { CreateCoachProfileDto } from './dto/create-coach-profile.dto';
import { JwtAuthGuard, OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Coaches')
@Controller('coaches')
export class CoachesController {
  constructor(private readonly coachesService: CoachesService) {}

  @Get()
  @ApiOperation({ summary: 'Discover coaches with search & filters' })
  async findAll(@Query() filter: CoachFilterDto) {
    const result = await this.coachesService.findAll(filter);
    return {
      data: result.data,
      meta: result.meta,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @Post()
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create coach profile (ORGANIZER & ADMIN)' })
  async createCoach(@Body() dto: CreateCoachProfileDto) {
    const coach = await this.coachesService.createCoachProfile(dto);
    return {
      message: 'Coach profile created successfully',
      data: coach,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Get('me/availability')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current coach availability slots (COACH only)' })
  async getMyAvailability(@CurrentUser('id') userId: string) {
    const slots = await this.coachesService.getAvailability(userId);
    return { data: slots };
  }

  @Get(':id/availability')
  @ApiOperation({ summary: 'Get availability slots for a coach by ID' })
  async getCoachAvailability(@Param('id') id: string) {
    const slots = await this.coachesService.getAvailability(id);
    return { data: slots };
  }

  @Get(':id/available-slots')
  @ApiOperation({ summary: 'Calculate real available slots for date & duration' })
  async getAvailableSlots(
    @Param('id') id: string,
    @Query('date') date: string,
    @Query('durationMinutes') durationStr?: string,
  ) {
    const duration = durationStr ? parseInt(durationStr, 10) : 60;
    const targetDate = date || new Date().toISOString().split('T')[0];
    const slots = await this.coachesService.getAvailableSlots(id, targetDate, duration);
    return { data: slots };
  }

  @Get(':id/pricing')
  @ApiOperation({ summary: 'Get pricing plans for a coach' })
  async getPricingPlans(@Param('id') id: string) {
    const plans = await this.coachesService.getPricingPlans(id);
    return { data: plans };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH, Role.ORGANIZER, Role.ADMIN)
  @Post(':id/pricing')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Add pricing plan for a coach' })
  async addPricingPlan(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @Body() dto: CreateCoachPricingDto,
  ) {
    const plan = await this.coachesService.addPricingPlan(userId, dto);
    return {
      message: 'Pricing plan added successfully',
      data: plan,
    };
  }

  @Get(':id/reviews')
  @ApiOperation({ summary: 'Get reviews for a coach' })
  async getReviews(@Param('id') id: string) {
    const reviews = await this.coachesService.getReviews(id);
    return { data: reviews };
  }

  @UseGuards(JwtAuthGuard)
  @Post(':id/reviews')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Add review for a coach (PLAYER via JWT)' })
  async addReview(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @Body() dto: CreateCoachReviewDto,
  ) {
    const review = await this.coachesService.addReview(id, userId, dto);
    return {
      message: 'Review submitted successfully',
      data: review,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Post('me/availability')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Add availability slot (COACH only)' })
  async addAvailability(
    @CurrentUser('id') userId: string,
    @Body() dto: CreateCoachAvailabilityDto,
  ) {
    const slot = await this.coachesService.addAvailability(userId, dto);
    return {
      message: 'Availability slot added successfully',
      data: slot,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Delete('me/availability/:availabilityId')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete availability slot (COACH only)' })
  async deleteAvailability(
    @Param('availabilityId') availabilityId: string,
    @CurrentUser('id') userId: string,
  ) {
    const slot = await this.coachesService.deleteAvailability(availabilityId, userId);
    return {
      message: 'Availability slot deleted successfully',
      data: slot,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Patch('me')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update coach profile (COACH only)' })
  async updateProfile(
    @CurrentUser('id') userId: string,
    @Body() dto: UpdateCoachDto,
  ) {
    const coach = await this.coachesService.updateProfile(userId, dto);
    return {
      message: 'Coach profile updated successfully',
      data: coach,
    };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('dashboard/stats')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get Coach Dashboard stats & summary metrics' })
  async getDashboardStats(@CurrentUser('id') currentUserId?: string) {
    const userId = currentUserId || 'system-organizer';
    const stats = await this.coachesService.getDashboardStats(userId);
    return { data: stats };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('me/profile')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current coach profile' })
  async getMyProfile(@CurrentUser('id') currentUserId?: string) {
    const userId = currentUserId || 'system-organizer';
    const profile = await this.coachesService.getOrCreateProfileByUserId(userId);
    return { data: profile };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.PLAYER)
  @Post(':coachId/request')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Player sends request to coach' })
  async sendRequest(
    @Param('coachId') coachId: string,
    @CurrentUser('id') playerId: string,
    @Body('mode') mode?: string,
    @Body('message') message?: string,
    @Body('sportId') sportId?: string,
  ) {
    const req = await this.coachesService.sendPlayerRequest(playerId, coachId, mode as any, message, sportId);
    return { message: 'Coach request sent successfully', data: req };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('me/requests')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get player requests for coach' })
  async getCoachRequests(@CurrentUser('id') currentUserId?: string, @Query('status') status?: string) {
    const userId = currentUserId || 'system-organizer';
    const reqs = await this.coachesService.getCoachRequests(userId, status);
    return { data: reqs };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Patch('me/requests/:id/accept')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Accept player request' })
  async acceptRequest(@CurrentUser('id') userId: string, @Param('id') id: string) {
    const rel = await this.coachesService.acceptCoachRequest(userId, id);
    return { message: 'Request accepted successfully', data: rel };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Patch('me/requests/:id/reject')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Reject player request' })
  async rejectRequest(@CurrentUser('id') userId: string, @Param('id') id: string) {
    const req = await this.coachesService.rejectCoachRequest(userId, id);
    return { message: 'Request rejected', data: req };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('me/players')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get connected players for coach' })
  async getMyPlayers(@CurrentUser('id') currentUserId?: string, @Query('search') search?: string) {
    const userId = currentUserId || 'system-organizer';
    const players = await this.coachesService.getMyPlayers(userId, search);
    return { data: players };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Get('me/players/:playerId')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get detailed player info for coach' })
  async getPlayerDetails(@CurrentUser('id') userId: string, @Param('playerId') playerId: string) {
    const details = await this.coachesService.getPlayerDetailsForCoach(userId, playerId);
    return { data: details };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Patch('me/players/:playerId/notes')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update private coach notes for player' })
  async updatePlayerNotes(
    @CurrentUser('id') userId: string,
    @Param('playerId') playerId: string,
    @Body('notes') notes: string,
  ) {
    const rel = await this.coachesService.updatePlayerNotes(userId, playerId, notes);
    return { message: 'Notes updated', data: rel };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Post('me/sessions')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create training session' })
  async createSession(@CurrentUser('id') userId: string, @Body() dto: any) {
    const session = await this.coachesService.createTrainingSession(userId, dto);
    return { message: 'Training session created successfully', data: session };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('me/sessions')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'List training sessions' })
  async getSessions(@CurrentUser('id') currentUserId?: string, @Query('status') status?: string) {
    const userId = currentUserId || 'system-organizer';
    const sessions = await this.coachesService.getTrainingSessions(userId, status);
    return { data: sessions };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH, Role.PLAYER)
  @Get('me/sessions/:id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get session details' })
  async getSessionById(@CurrentUser('id') userId: string, @Param('id') id: string) {
    const session = await this.coachesService.getTrainingSessionById(userId, id);
    return { data: session };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Patch('me/sessions/:id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update training session' })
  async updateSession(@CurrentUser('id') userId: string, @Param('id') id: string, @Body() dto: any) {
    const session = await this.coachesService.updateTrainingSession(userId, id, dto);
    return { message: 'Session updated', data: session };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Delete('me/sessions/:id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Cancel training session' })
  async cancelSession(@CurrentUser('id') userId: string, @Param('id') id: string) {
    const session = await this.coachesService.cancelTrainingSession(userId, id);
    return { message: 'Session cancelled', data: session };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.PLAYER)
  @Post('me/sessions/:id/join')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Player joins training session' })
  async joinSession(@CurrentUser('id') playerId: string, @Param('id') id: string) {
    const participant = await this.coachesService.joinTrainingSession(playerId, id);
    return { message: 'Joined training session', data: participant };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Post('me/sessions/:id/attendance')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mark attendance for session' })
  async markAttendance(
    @CurrentUser('id') userId: string,
    @Param('id') id: string,
    @Body('records') records: Array<{ playerId: string; status: 'PRESENT' | 'ABSENT' | 'LATE'; remarks?: string }>,
  ) {
    const res = await this.coachesService.markSessionAttendance(userId, id, records);
    return { message: 'Attendance recorded successfully', data: res };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Post('me/players/:playerId/performance')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Add player performance entry' })
  async addPerformance(
    @CurrentUser('id') userId: string,
    @Param('playerId') playerId: string,
    @Body() dto: any,
  ) {
    const perf = await this.coachesService.addPlayerPerformance(userId, playerId, dto);
    return { message: 'Performance recorded successfully', data: perf };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH, Role.PLAYER)
  @Get('me/players/:playerId/performance')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get player performance history' })
  async getPerformanceHistory(
    @CurrentUser('id') userId: string,
    @Param('playerId') playerId: string,
  ) {
    const perf = await this.coachesService.getPlayerPerformanceHistory(userId, playerId);
    return { data: perf };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Post('me/training-plans')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create training plan' })
  async createTrainingPlan(@CurrentUser('id') userId: string, @Body() dto: any) {
    const plan = await this.coachesService.createTrainingPlan(userId, dto);
    return { message: 'Training plan created', data: plan };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Post('me/plans')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create training plan (alias)' })
  async createPlanAlias(@CurrentUser('id') currentUserId: string | undefined, @Body() dto: any) {
    const userId = currentUserId || 'system-organizer';
    const plan = await this.coachesService.createTrainingPlan(userId, dto);
    return { message: 'Training plan created', data: plan };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('me/training-plans')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get training plans' })
  async getTrainingPlans(@CurrentUser('id') currentUserId?: string) {
    const userId = currentUserId || 'system-organizer';
    const plans = await this.coachesService.getTrainingPlans(userId);
    return { data: plans };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('me/plans')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get training plans (alias)' })
  async getPlansAlias(@CurrentUser('id') currentUserId?: string) {
    const userId = currentUserId || 'system-organizer';
    const plans = await this.coachesService.getTrainingPlans(userId);
    return { data: plans };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Delete('me/training-plans/:id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete training plan' })
  async deleteTrainingPlan(@CurrentUser('id') userId: string, @Param('id') id: string) {
    await this.coachesService.deleteTrainingPlan(userId, id);
    return { message: 'Training plan deleted' };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Delete('me/plans/:id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete training plan (alias)' })
  async deletePlanAlias(@CurrentUser('id') currentUserId: string | undefined, @Param('id') id: string) {
    const userId = currentUserId || 'system-organizer';
    await this.coachesService.deleteTrainingPlan(userId, id);
    return { message: 'Training plan deleted' };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Get('me/payments')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get coach earnings & payments' })
  async getEarnings(@CurrentUser('id') userId: string) {
    const earnings = await this.coachesService.getCoachEarnings(userId);
    return { data: earnings };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.COACH)
  @Get('me/matches')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get coach authorized matches & events' })
  async getMatches(@CurrentUser('id') userId: string) {
    const matches = await this.coachesService.getCoachMatches(userId);
    return { data: matches };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get coach profile details by coach ID or user ID' })
  async findOne(@Param('id') id: string) {
    const coach = await this.coachesService.findOne(id);
    return { data: coach };
  }

  @Patch(':id/verification')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update coach verification status (ADMIN only)' })
  async updateVerification(
    @Param('id') id: string,
    @Body('status') status: 'APPROVED' | 'VERIFIED' | 'REJECTED',
  ) {
    const coach = await this.coachesService.updateVerificationStatus(id, status);
    return {
      message: `Coach verification status updated to ${coach.verificationStatus}`,
      data: coach,
    };
  }

  @Get(':id/notes')
  @ApiOperation({ summary: 'Get notes created by coach' })
  async getCoachNotes(@Param('id') coachId: string) {
    const notes = await this.coachesService.getCoachNotes(coachId);
    return { data: notes };
  }

  @Post(':id/notes')
  @ApiOperation({ summary: 'Create note for coach session' })
  async createCoachNote(@Param('id') coachId: string, @Body() dto: any) {
    const note = await this.coachesService.createCoachNote(coachId, dto);
    return { message: 'Note recorded successfully', data: note };
  }
}
