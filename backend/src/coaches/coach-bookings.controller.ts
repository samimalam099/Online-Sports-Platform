import {
  Controller,
  Get,
  Post,
  Patch,
  Param,
  Body,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { CoachesService } from './coaches.service';
import { CreateCoachBookingDto } from './dto/create-coach-booking.dto';
import { OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('Coach Bookings')
@Controller('coach-bookings')
@UseGuards(OptionalJwtAuthGuard)
@ApiBearerAuth()
export class CoachBookingsController {
  constructor(private readonly coachesService: CoachesService) {}

  @Post()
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
    @CurrentUser('id') userId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const targetUserId = userId || queryUserId || '';
    const bookings = await this.coachesService.getPlayerBookings(targetUserId);
    return { data: bookings };
  }

  @Patch(':id/cancel')
  @ApiOperation({ summary: 'Cancel a coach booking' })
  async cancelBooking(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @Body('reason') reason?: string,
  ) {
    const booking = await this.coachesService.cancelBooking(id, userId, reason);
    return {
      message: 'Coach booking cancelled successfully',
      data: booking,
    };
  }
}
