import { Controller, Get, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Controller('admin/bookings')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminBookingsController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  async getBookings(
    @Query('bookingType') bookingType?: string,
    @Query('status') status?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const pageNum = parseInt(page, 10);
    const limitNum = parseInt(limit, 10);
    const skip = (pageNum - 1) * limitNum;

    if (bookingType === 'COACH') {
      const where: any = {};
      if (status) where.status = status as any;

      const [bookings, total] = await Promise.all([
        this.prisma.coachBooking.findMany({
          where,
          include: {
            player: { select: { id: true, name: true, email: true, mobile: true } },
            coach: { include: { user: { select: { id: true, name: true } } } },
            sport: true,
          },
          orderBy: { createdAt: 'desc' },
          skip,
          take: limitNum,
        }),
        this.prisma.coachBooking.count({ where }),
      ]);

      const mapped = bookings.map((b) => ({
        id: b.id,
        userId: b.playerId,
        user: b.player,
        groundId: b.coachId,
        bookingType: 'COACH',
        title: `Coach Session: ${b.coach?.user?.name || 'Coach'} (${b.mode})`,
        venueName: b.locationAddress || 'Online / Turf',
        city: b.date,
        bookingDate: b.date,
        startTime: b.startTime,
        endTime: b.endTime,
        amount: b.amount,
        status: b.status,
        createdAt: b.createdAt,
      }));

      return {
        data: mapped,
        meta: {
          page: pageNum,
          limit: limitNum,
          total,
          totalPages: Math.ceil(total / limitNum) || 1,
        },
      };
    }

    const where: any = {};
    if (bookingType && bookingType !== 'ALL') where.bookingType = bookingType as any;
    if (status) where.status = status as any;

    const [bookings, total] = await Promise.all([
      this.prisma.booking.findMany({
        where,
        include: {
          user: {
            select: { id: true, name: true, email: true, mobile: true },
          },
        },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limitNum,
      }),
      this.prisma.booking.count({ where }),
    ]);

    return {
      data: bookings,
      meta: {
        page: pageNum,
        limit: limitNum,
        total,
        totalPages: Math.ceil(total / limitNum) || 1,
      },
    };
  }

  @Patch(':id/status')
  async updateStatus(@Param('id') id: string, @Body('status') status: any) {
    try {
      const booking = await this.prisma.booking.update({
        where: { id },
        data: { status },
      });
      return { data: booking };
    } catch {
      const coachBooking = await this.prisma.coachBooking.update({
        where: { id },
        data: { status },
      });
      return { data: coachBooking };
    }
  }
}
