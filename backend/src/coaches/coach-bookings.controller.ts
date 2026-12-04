import {
  Controller,
  Get,
  Post,
  Patch,
  Param,
  Body,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { CoachesService } from './coaches.service';
import { CreateCoachBookingDto } from './dto/create-coach-booking.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { CancellationRefundService } from '../cancellation/cancellation-refund.service';

@ApiTags('Coach Bookings')
@Controller('coach-bookings')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class CoachBookingsController {
  constructor(
    private readonly coachesService: CoachesService,
    private readonly cancellationService: CancellationRefundService,
  ) {}

  @Post()
  @UseGuards(RolesGuard)
  @Roles(Role.PLAYER)
  @ApiOperation({ summary: 'Create a coach booking (authenticated PLAYER via JWT)' })
  async createBooking(
    @CurrentUser('id') userId: string,
    @Body() dto: CreateCoachBookingDto,
  ) {
    const booking = await this.coachesService.createBooking(userId, dto);
    return {
      message: 'Coach session booked successfully',
      data: booking,
    };
  }

  @Get('my')
  @ApiOperation({ summary: 'Get my coach bookings (authenticated user)' })
  async getMyBookings(
    @CurrentUser('id') userId: string,
  ) {
    const bookings = await this.coachesService.getPlayerBookings(userId);
    return { data: bookings };
  }

  @Patch(':id/cancel')
  @ApiOperation({ summary: 'Cancel a coach booking' })
  async cancelBooking(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body('reason') reason?: string,
  ) {
    const booking = await this.cancellationService.cancelBooking(
      id,
      userId,
      role,
      reason || 'Cancelled by user',
    );
    return {
      message: 'Coach booking cancelled successfully',
      data: booking,
    };
  }
}
