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
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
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
}
