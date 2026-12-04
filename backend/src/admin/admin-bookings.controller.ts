import { BadRequestException, Controller, Get, Patch, Param, Body, Query, UseGuards, NotFoundException } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { CancellationRefundService } from '../cancellation/cancellation-refund.service';
import { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Controller('admin/bookings')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminBookingsController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly cancellationService: CancellationRefundService,
  ) {}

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

      const mapped = bookings.map((booking) => this.mapCoachBooking(booking));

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

    if (bookingType === 'ACADEMY' || bookingType === 'ACADEMY_SESSION' || bookingType === 'ACADEMY_MEMBERSHIP') {
      const where: any = {};
      if (status) {
        where.status = status === 'CONFIRMED' ? 'ACTIVE' : (status as any);
      }

      const [memberships, total] = await Promise.all([
        this.prisma.academyMembership.findMany({
          where,
          include: {
            player: { include: { user: { select: { id: true, name: true, email: true, mobile: true } } } },
            academy: true,
            sport: true,
          },
          orderBy: { createdAt: 'desc' },
          skip,
          take: limitNum,
        }),
        this.prisma.academyMembership.count({ where }),
      ]);

      return {
        data: memberships.map((m) => this.mapAcademyMembership(m)),
        meta: {
          page: pageNum,
          limit: limitNum,
          total,
          totalPages: Math.ceil(total / limitNum) || 1,
        },
      };
    }

    if (bookingType && bookingType !== 'ALL') {
      const where: any = { bookingType: bookingType as any };
      if (status) where.status = status as any;

      const [bookings, total] = await Promise.all([
        this.prisma.booking.findMany({
          where,
          include: {
            user: { select: { id: true, name: true, email: true, mobile: true } },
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

    // Default or ALL: combine the supported booking records without treating memberships as sessions.
    const [groundBookings, groundTotal, academyMemberships, academyTotal, coachBookings, coachTotal] = await Promise.all([
      this.prisma.booking.findMany({
        where: status ? { status: status as any } : {},
        include: {
          user: {
            select: { id: true, name: true, email: true, mobile: true },
          },
        },
        orderBy: { createdAt: 'desc' },
        take: limitNum * pageNum,
      }),
      this.prisma.booking.count({ where: status ? { status: status as any } : {} }),
      this.prisma.academyMembership.findMany({
        where: status ? { status: (status === 'CONFIRMED' ? 'ACTIVE' : status) as any } : {},
        include: {
          player: { include: { user: { select: { id: true, name: true, email: true, mobile: true } } } },
          academy: true,
          sport: true,
        },
        orderBy: { createdAt: 'desc' },
        take: limitNum * pageNum,
      }),
      this.prisma.academyMembership.count({ where: status ? { status: (status === 'CONFIRMED' ? 'ACTIVE' : status) as any } : {} }),
      this.prisma.coachBooking.findMany({
        where: status ? { status: status as any } : {},
        include: {
          player: { select: { id: true, name: true, email: true, mobile: true } },
          coach: { include: { user: { select: { id: true, name: true } } } },
          sport: true,
        },
        orderBy: { createdAt: 'desc' },
        take: limitNum * pageNum,
      }),
      this.prisma.coachBooking.count({ where: status ? { status: status as any } : {} }),
    ]);

    const combined = [
      ...groundBookings,
      ...academyMemberships.map((m) => this.mapAcademyMembership(m)),
      ...coachBookings.map((booking) => this.mapCoachBooking(booking)),
    ].sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

    const total = groundTotal + academyTotal + coachTotal;
    return {
      data: combined.slice(skip, skip + limitNum),
      meta: {
        page: pageNum,
        limit: limitNum,
        total,
        totalPages: Math.ceil(total / limitNum) || 1,
      },
    };
  }

  private mapAcademyMembership(m: any) {
    return {
      id: m.id,
      userId: m.player?.userId,
      user: m.player?.user,
      groundId: m.academyId,
      bookingType: 'ACADEMY_MEMBERSHIP',
      title: `Academy: ${m.academy?.academyName || 'Academy'} (${m.sport?.name || 'Sport'} - ${m.planName || 'Standard'})`,
      venueName: m.academy?.academyName || 'Sports Academy',
      city: m.academy?.city || '',
      bookingDate: m.joinedAt || m.createdAt,
      amount: m.fee,
      status: m.status === 'PENDING' ? 'PENDING' : m.status === 'ACTIVE' ? 'CONFIRMED' : m.status,
      createdAt: m.createdAt,
    };
  }

  private mapCoachBooking(booking: any) {
    return {
      id: booking.id,
      userId: booking.playerId,
      user: booking.player,
      groundId: booking.coachId,
      bookingType: 'COACH',
      title: `Coach Session: ${booking.coach?.user?.name || 'Coach'} (${booking.mode})`,
      venueName: booking.locationAddress || 'Online / Turf',
      bookingDate: booking.date,
      startTime: booking.startTime,
      endTime: booking.endTime,
      amount: booking.amount,
      status: booking.status,
      createdAt: booking.createdAt,
    };
  }

  @Patch(':id/status')
  async updateStatus(
    @Param('id') id: string,
    @Body() body: { status: string; reason?: string },
    @CurrentUser('id') adminId: string,
  ) {
    if (body.status === 'CANCELLED') {
      const membership = await this.prisma.academyMembership.findUnique({ where: { id } });
      if (membership) {
        throw new BadRequestException('Academy memberships cannot be cancelled through booking moderation');
      }

      return this.cancellationService.cancelBooking(
        id,
        adminId,
        Role.ADMIN,
        body.reason?.trim() || 'Cancelled by administrator',
      );
    }

    if (body.status !== 'CONFIRMED') {
      throw new BadRequestException('Only confirmation and policy-based cancellation are supported');
    }

    const booking = await this.prisma.booking.findUnique({ where: { id } });
    if (booking) {
      if (booking.status === 'CONFIRMED') return { data: booking };
      if (booking.status !== 'PENDING') {
        throw new BadRequestException(`Booking cannot be confirmed from ${booking.status}`);
      }
      const result = await this.prisma.booking.updateMany({
        where: { id, status: 'PENDING' },
        data: { status: 'CONFIRMED' },
      });
      if (result.count !== 1) throw new BadRequestException('Booking status changed; reload and retry');
      return { data: await this.prisma.booking.findUnique({ where: { id } }) };
    }

    const coachBooking = await this.prisma.coachBooking.findUnique({ where: { id } });
    if (coachBooking) {
      if (coachBooking.status === 'CONFIRMED') return { data: coachBooking };
      if (coachBooking.status !== 'PENDING') {
        throw new BadRequestException(`Coach booking cannot be confirmed from ${coachBooking.status}`);
      }
      const result = await this.prisma.coachBooking.updateMany({
        where: { id, status: 'PENDING' },
        data: { status: 'CONFIRMED' },
      });
      if (result.count !== 1) throw new BadRequestException('Booking status changed; reload and retry');
      return { data: await this.prisma.coachBooking.findUnique({ where: { id } }) };
    }

    if (await this.prisma.academyMembership.findUnique({ where: { id } })) {
      throw new BadRequestException('Academy memberships must be managed through academy membership moderation');
    }
    throw new NotFoundException('Booking not found');
  }
}
