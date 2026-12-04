import {
  Controller,
  Post,
  Get,
  Param,
  Body,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CancellationRefundService } from './cancellation-refund.service';
import { CancelBookingDto } from './dto/cancel-booking.dto';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Bookings Cancellation & Refunds')
@Controller('bookings')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class BookingsCancellationController {
  constructor(
    private readonly cancellationService: CancellationRefundService,
  ) {}

  @Post(':id/cancellation-quote')
  @ApiOperation({
    summary:
      'Calculate cancellation eligibility and refund breakdown quote before confirming cancellation',
  })
  async getCancellationQuote(
    @Param('id') bookingId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    return this.cancellationService.calculateCancellationQuote(
      bookingId,
      userId,
      role,
    );
  }

  @Post(':id/cancel')
  @ApiOperation({
    summary:
      'Confirm and execute cancellation of booking with policy-compliant refund processing',
  })
  async cancelBooking(
    @Param('id') bookingId: string,
    @Body() dto: CancelBookingDto,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    return this.cancellationService.cancelBooking(
      bookingId,
      userId,
      role,
      dto.reason,
      dto.policyVersionId,
    );
  }

  @Get(':id/refund-status')
  @ApiOperation({
    summary: 'Get cancellation and refund processing status for a booking',
  })
  async getRefundStatus(
    @Param('id') bookingId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    return this.cancellationService.getBookingRefundStatus(
      bookingId,
      userId,
      role,
    );
  }
}
