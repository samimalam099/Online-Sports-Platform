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
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { CoachesService } from './coaches.service';
import { UpdateCoachDto } from './dto/update-coach.dto';
import { CoachFilterDto } from './dto/coach-filter.dto';
import { CreateCoachAvailabilityDto } from './dto/coach-availability.dto';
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
