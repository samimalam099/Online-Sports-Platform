import {
  Controller,
  Post,
  Get,
  Param,
  Body,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard, OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CancellationRefundService } from './cancellation-refund.service';
import { CancelBookingDto } from './dto/cancel-booking.dto';

@ApiTags('Bookings Cancellation & Refunds')
@Controller('bookings')
@UseGuards(OptionalJwtAuthGuard)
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
  async getCancellationQuote(@Param('id') bookingId: string, @Req() req: any) {
    const userId = req.user?.id || req.user?.sub || 'system-user-id';
    const role = req.user?.role || 'PLAYER';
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
    @Req() req: any,
  ) {
    const userId = req.user?.id || req.user?.sub || 'system-user-id';
    const role = req.user?.role || 'PLAYER';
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
  async getRefundStatus(@Param('id') bookingId: string, @Req() req: any) {
    const userId = req.user.id || req.user.sub;
    const role = req.user.role;
    return this.cancellationService.getBookingRefundStatus(
      bookingId,
      userId,
      role,
    );
  }
}
