import { Controller, Get, Patch, Delete, Param, Body, Query, UseGuards, NotFoundException } from '@nestjs/common';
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

      const mapped = bookings.map((b: any) => ({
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

    if (bookingType === 'ACADEMY' || bookingType === 'ACADEMY_SESSION') {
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

    // Default or ALL: Combine Ground bookings + Academy session enrollments
    const [groundBookings, groundTotal, academyMemberships, academyTotal] = await Promise.all([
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
    ]);

    const combined = [
      ...groundBookings,
      ...academyMemberships.map((m) => this.mapAcademyMembership(m)),
    ].sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

    const total = groundTotal + academyTotal;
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
    const bookingDateStr = m.joinedAt ? new Date(m.joinedAt).toISOString().split('T')[0] : (m.createdAt ? new Date(m.createdAt).toISOString().split('T')[0] : new Date().toISOString().split('T')[0]);
    return {
      id: m.id,
      userId: m.player?.userId,
      user: m.player?.user,
      groundId: m.academyId,
      bookingType: 'ACADEMY_SESSION',
      title: `Academy: ${m.academy?.academyName || 'Academy'} (${m.sport?.name || 'Sport'} - ${m.planName || 'Standard'})`,
      venueName: m.academy?.academyName || 'Sports Academy',
      city: m.academy?.city || 'Jaipur',
      bookingDate: bookingDateStr,
      startTime: m.academy?.openingTime || '06:00 AM',
      endTime: m.academy?.closingTime || '08:00 AM',
      amount: m.fee,
      status: m.status === 'PENDING' ? 'PENDING' : m.status === 'ACTIVE' ? 'CONFIRMED' : m.status,
      createdAt: m.createdAt,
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
      try {
        const coachBooking = await this.prisma.coachBooking.update({
          where: { id },
          data: { status },
        });
        return { data: coachBooking };
      } catch {
        const academyMembership = await this.prisma.academyMembership.update({
          where: { id },
          data: { status: status === 'CONFIRMED' ? 'ACTIVE' : status },
        });
        return { data: academyMembership };
      }
    }
  }

  @Delete(':id')
  async deleteBooking(@Param('id') id: string) {
    // 1. Try ground booking
    try {
      const b = await this.prisma.booking.findUnique({ where: { id } });
      if (b) {
        await this.prisma.booking.delete({ where: { id } });
        return { message: 'Ground booking deleted successfully' };
      }
    } catch {}

    // 2. Try academy membership
    try {
      const m = await this.prisma.academyMembership.findUnique({ where: { id } });
      if (m) {
        await this.prisma.academyMembership.delete({ where: { id } });
        return { message: 'Academy membership deleted successfully' };
      }
    } catch {}

    // 3. Try coach booking
    try {
      const cb = await this.prisma.coachBooking.findUnique({ where: { id } });
      if (cb) {
        await this.prisma.coachBooking.delete({ where: { id } });
        return { message: 'Coach booking deleted successfully' };
      }
    } catch {}

    return { message: 'Booking already deleted or not found', success: true };
  }
}
