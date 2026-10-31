import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  UnauthorizedException,
  Optional,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateGroundDto } from './dto/create-ground.dto';
import { CreateGroundBookingDto } from './dto/create-ground-booking.dto';
import { NotificationsService } from '../notifications/notifications.service';
import { Role } from '@prisma/client';

import { GroundVerificationStatus } from '@prisma/client';
import { CancellationRefundService } from '../cancellation/cancellation-refund.service';
import { WalletService } from '../wallet/wallet.service';
import { LocationsService } from '../locations/locations.service';

@Injectable()
export class GroundsService {
  private readonly venueCancellationPolicies = new Map<string, any>();

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
    private readonly cancellationService: CancellationRefundService,
    private readonly walletService: WalletService,
    @Optional() private readonly locationsService?: LocationsService,
  ) {}

  private async resolveCoordinates(
    address?: string,
    city?: string,
    lat?: number,
    lng?: number,
  ): Promise<{ latitude: number | null; longitude: number | null }> {
    const isDefaultJaipurCenter =
      lat !== undefined &&
      lat !== null &&
      lng !== undefined &&
      lng !== null &&
      Math.abs(lat - 26.9124) < 0.001 &&
      Math.abs(lng - 75.7873) < 0.001;

    if (
      lat !== undefined &&
      lat !== null &&
      lng !== undefined &&
      lng !== null &&
      lat !== 0 &&
      lng !== 0 &&
      !isDefaultJaipurCenter
    ) {
      return { latitude: lat, longitude: lng };
    }

    if (this.locationsService && address && address.trim().length > 1) {
      try {
        const query = `${address}${city ? ', ' + city : ''}`;
        const results = await this.locationsService.searchLocation(query);
        if (results && results.length > 0) {
          const match = results[0];
          return { latitude: match.latitude, longitude: match.longitude };
        }
      } catch (e) {
        // Fallback
      }
    }

    return {
      latitude: lat !== undefined && lat !== 0 ? lat : null,
      longitude: lng !== undefined && lng !== 0 ? lng : null,
    };
  }

  async findAll(query?: {
    city?: string;
    groundType?: string;
    sport?: string;
    search?: string;
    ownerId?: string;
    latitude?: number;
    longitude?: number;
    radius?: number;
    includeUnverified?: boolean;
  }) {
    const where: any = { isActive: true };

    if (query?.ownerId) {
      where.ownerId = query.ownerId;
    }

    if (!query?.includeUnverified) {
      where.verificationStatus = GroundVerificationStatus.VERIFIED;
      where.isVerified = true;
    }

    if (query?.city) {
      where.city = { contains: query.city };
    }

    if (query?.groundType) {
      where.groundType = query.groundType.toUpperCase();
    }

    if (query?.search) {
      where.OR = [
        { name: { contains: query.search } },
        { address: { contains: query.search } },
        { city: { contains: query.search } },
      ];
    }

    let grounds = await this.prisma.ground.findMany({
      where,
      orderBy: { createdAt: 'desc' },
    });

    if (query?.sport && query.sport.trim() !== '' && query.sport.toLowerCase() !== 'all') {
      const s = query.sport.toLowerCase().replace(/_/g, '-');
      grounds = grounds.filter((g) => {
        const gt = (g.groundType || '').toLowerCase().replace(/_/g, '-');
        if (gt.includes(s) || s.includes(gt)) return true;
        if (Array.isArray(g.sports)) {
          return (g.sports as any[]).some((sp) => {
            const str = String(sp).toLowerCase().replace(/_/g, '-');
            return str.includes(s) || s.includes(str);
          });
        }
        return false;
      });
    }

    if (query?.latitude !== undefined && query?.longitude !== undefined) {
      const lat = Number(query.latitude);
      const lng = Number(query.longitude);
      const radius = Number(query.radius) || 25;

      const filteredByDist = grounds.filter((g) => {
        if (g.latitude !== null && g.longitude !== null) {
          const dist = this.calculateDistanceKm(lat, lng, g.latitude, g.longitude);
          return dist <= radius;
        }
        return false;
      });
      if (filteredByDist.length > 0) {
        grounds = filteredByDist;
      }
    }

    return grounds;
  }

  async findMyGrounds(ownerId: string) {
    return this.prisma.ground.findMany({
      where: { ownerId, isActive: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  private calculateDistanceKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const p = 0.017453292519943295;
    const a =
      0.5 -
      Math.cos((lat2 - lat1) * p) / 2 +
      (Math.cos(lat1 * p) * Math.cos(lat2 * p) * (1 - Math.cos((lon2 - lon1) * p))) / 2;
    return 12742 * Math.asin(Math.sqrt(a));
  }

  async findOne(id: string) {
    const ground = await this.prisma.ground.findUnique({
      where: { id },
    });

    if (!ground) {
      throw new NotFoundException(`Ground with ID '${id}' not found`);
    }

    return ground;
  }

  async create(data: CreateGroundDto, ownerId?: string, userRole?: Role | string) {
    const slug =
      data.name.toLowerCase().replace(/[^a-z0-9]+/g, '-') + '-' + Date.now();

    const effectiveOwnerId = ownerId || data.ownerId || null;
    const isAdmin = userRole === Role.ADMIN || userRole === 'ADMIN';
    const initialStatus = isAdmin
      ? GroundVerificationStatus.VERIFIED
      : GroundVerificationStatus.PENDING_VERIFICATION;
    const isVerifiedBool = isAdmin;

    const coords = await this.resolveCoordinates(data.address, data.city, data.latitude, data.longitude);

    return this.prisma.ground.create({
      data: {
        name: data.name,
        slug,
        ownerId: effectiveOwnerId,
        city: data.city || 'Mumbai',
        state: data.state || 'Maharashtra',
        country: data.country || 'India',
        address: data.address ? data.address.replace(/^[\s,]+|[\s,]+$/g, '').trim() : '',
        latitude: coords.latitude,
        longitude: coords.longitude,
        groundType: (data.groundType?.toUpperCase() as any) || 'OUTDOOR',
        sports: data.sports || ['Cricket', 'Football'],
        pricePerHour: data.pricePerHour !== undefined ? data.pricePerHour : 500,
        weekendPrice: data.weekendPrice !== undefined ? data.weekendPrice : (data.pricePerHour || 500) * 1.2,
        peakHourPrice: data.peakHourPrice !== undefined ? data.peakHourPrice : (data.pricePerHour || 500) * 1.3,
        openingTime: data.openingTime || '06:00',
        closingTime: data.closingTime || '23:00',
        availableDays: data.availableDays || ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'],
        contactPhone: data.contactPhone || null,
        contactEmail: data.contactEmail || null,
        description: data.description || '',
        facilities: data.facilities || ['Lighting', 'Parking', 'Changing Room'],
        images: data.images || [],
        verificationStatus: initialStatus,
        isVerified: isVerifiedBool,
        isActive: data.isActive !== undefined ? data.isActive : true,
      },
    });
  }

  async submitForVerification(id: string, ownerId: string) {
    const ground = await this.findOne(id);
    if (ground.ownerId && ground.ownerId !== ownerId) {
      throw new ForbiddenException('You are not authorized to resubmit this ground');
    }

    return this.prisma.ground.update({
      where: { id },
      data: {
        verificationStatus: GroundVerificationStatus.PENDING_VERIFICATION,
        rejectionReason: null,
      },
    });
  }

  async update(id: string, data: Partial<CreateGroundDto>, ownerId?: string, userRole?: Role | string) {
    const ground = await this.findOne(id);

    const isAdmin = userRole === Role.ADMIN || userRole === 'ADMIN';
    const isOwner = !!(ground.ownerId && ground.ownerId === ownerId);
    const isAuthorized = isAdmin || !ground.ownerId || isOwner;

    if (!isAuthorized) {
      throw new ForbiddenException('You do not have permission to modify this ground. Only the venue owner or an admin may modify it.');
    }

    let resolvedCoords: { latitude: number | null; longitude: number | null } | undefined;
    if (data.address !== undefined || data.latitude !== undefined || data.longitude !== undefined) {
      resolvedCoords = await this.resolveCoordinates(
        data.address ?? ground.address ?? '',
        data.city ?? ground.city ?? '',
        data.latitude ?? (ground.latitude !== null ? ground.latitude : undefined),
        data.longitude ?? (ground.longitude !== null ? ground.longitude : undefined),
      );
    }

    return this.prisma.ground.update({
      where: { id },
      data: {
        ...data,
        ...(resolvedCoords ? { latitude: resolvedCoords.latitude, longitude: resolvedCoords.longitude } : {}),
        ...(data.address !== undefined ? { address: data.address.replace(/^[\s,]+|[\s,]+$/g, '').trim() } : {}),
        ...(data.groundType ? { groundType: data.groundType.toUpperCase() } : {}),
        ...(!ground.ownerId && ownerId ? { ownerId } : {}),
      },
    });
  }

  async remove(id: string) {
    await this.findOne(id);
    try {
      return await this.prisma.ground.delete({
        where: { id },
      });
    } catch (_) {
      return await this.prisma.ground.update({
        where: { id },
        data: { isActive: false },
      });
    }
  }

  async getSlots(groundId: string, dateStr?: string, resourceId?: string) {
    const ground = await this.findOne(groundId);

    const dStr = (dateStr || new Date().toISOString().split('T')[0]).split('T')[0];
    const startWindow = new Date(`${dStr}T00:00:00.000Z`);
    startWindow.setHours(startWindow.getHours() - 12);
    const endWindow = new Date(`${dStr}T23:59:59.999Z`);
    endWindow.setHours(endWindow.getHours() + 12);

    const existingBookings = await this.prisma.booking.findMany({
      where: {
        bookingType: 'GROUND',
        OR: [
          { groundId: ground.id },
          { venueName: ground.name },
        ],
        bookingDate: { gte: startWindow, lte: endWindow },
        status: { in: ['PENDING', 'CONFIRMED'] },
      },
    });

    const dayBookings = existingBookings.filter((b) => {
      const bDateStr = b.bookingDate.toISOString().split('T')[0];
      const bLocalStr = new Date(b.bookingDate.getTime() + 5.5 * 3600 * 1000).toISOString().split('T')[0];
      return bDateStr === dStr || bLocalStr === dStr;
    });

    const parseMins = (str: string) => {
      if (!str) return 0;
      const s = str.trim().toUpperCase();
      const isPM = s.endsWith('PM');
      const isAM = s.endsWith('AM');
      const clean = s.replace(/(AM|PM)/g, '').trim();
      const parts = clean.split(':');
      let hours = parseInt(parts[0], 10) || 0;
      const minutes = parseInt(parts[1] || '0', 10) || 0;
      if (isPM && hours < 12) hours += 12;
      else if (isAM && hours === 12) hours = 0;
      return hours * 60 + minutes;
    };

    // Ground configured operating hours
    const openMins = parseMins(ground.openingTime || '06:00');
    const closeMins = parseMins(ground.closingTime || '23:00');
    const startHour = Math.max(0, Math.floor(openMins / 60));
    const endHour = Math.min(24, Math.ceil(closeMins / 60));

    // Pricing rules: weekend & peak hours
    const bDate = new Date(`${dStr}T00:00:00.000Z`);
    const dayOfWeek = isNaN(bDate.getTime()) ? 1 : bDate.getUTCDay();
    const isWeekend = dayOfWeek === 0 || dayOfWeek === 6;
    const baseHourPrice = isWeekend && ground.weekendPrice ? ground.weekendPrice : ground.pricePerHour;

    // Check if slot is in the past for today's date in IST
    const nowUtc = new Date();
    const nowIst = new Date(nowUtc.getTime() + 5.5 * 3600 * 1000);
    const todayStr = nowIst.toISOString().split('T')[0];
    const currentMins = nowIst.getUTCHours() * 60 + nowIst.getUTCMinutes();
    const isPastDate = dStr < todayStr;
    const isToday = dStr === todayStr;

    const slots: { id: string; startTime: string; endTime: string; price: number; isAvailable: boolean; isBooked: boolean; isPast: boolean; status: string }[] = [];
    for (let hour = startHour; hour < endHour; hour++) {
      const slotStartMins = hour * 60;
      const slotEndMins = (hour + 1) * 60;
      const startTime = `${hour.toString().padStart(2, '0')}:00`;
      const endTime = `${(hour + 1).toString().padStart(2, '0')}:00`;

      const isBooked = dayBookings.some((b) => {
        const bStart = parseMins(b.startTime);
        const bEnd = parseMins(b.endTime);
        return bStart < slotEndMins && bEnd > slotStartMins;
      });

      const isPast = isPastDate || (isToday && slotStartMins <= currentMins);
      const isAvailable = !isBooked && !isPast;

      let price = baseHourPrice;
      if (hour >= 18 && hour < 22 && ground.peakHourPrice) {
        price = ground.peakHourPrice;
      }

      slots.push({
        id: `slot_${groundId}_${hour}`,
        startTime,
        endTime,
        price,
        isAvailable,
        isBooked,
        isPast,
        status: isBooked ? 'BOOKED' : (isPast ? 'EXPIRED' : 'AVAILABLE'),
      });
    }

    return slots;
  }

  private async sendGroundBookingNotifications(
    ground: any,
    user: any,
    booking: any,
  ) {
    try {
      const bookerName = user?.name || 'A customer';
      const slotInfo = `${booking.startTime || ''} - ${booking.endTime || ''}`.trim();
      const dateStr = booking.bookingDate ? new Date(booking.bookingDate).toISOString().split('T')[0] : '';

      // 1. Send confirmation notification to the booking User
      await this.notificationsService.createNotification({
        userId: booking.userId,
        title: 'Ground Booking Confirmed! 🏟️',
        message: `Your booking for ${booking.title || ground.name} on ${dateStr} (${slotInfo}) has been confirmed.`,
        type: 'GROUND_BOOKING',
        metadata: {
          groundId: ground.id,
          bookingId: booking.id,
          venueName: ground.name,
          slot: slotInfo,
          date: dateStr,
        },
      });

      // 2. Send instant notification to Ground Owner
      if (ground.ownerId && ground.ownerId !== booking.userId) {
        await this.notificationsService.createNotification({
          userId: ground.ownerId,
          title: 'New Ground Booking Just Now! 🏟️',
          message: `${bookerName} just booked ${booking.title || ground.name} for ${dateStr} (${slotInfo}).`,
          type: 'GROUND_BOOKING',
          metadata: {
            groundId: ground.id,
            bookingId: booking.id,
            venueName: ground.name,
            bookerId: booking.userId,
            bookerName,
            slot: slotInfo,
            date: dateStr,
          },
        });
      }
    } catch {
      // ignore notification errors
    }
  }

  async createBooking(userId: string, groundId: string, dto: CreateGroundBookingDto) {
    const ground = await this.findOne(groundId);

    if (!ground.isActive) {
      throw new BadRequestException('Ground is currently inactive and cannot be booked');
    }

    if (
      ground.verificationStatus === GroundVerificationStatus.REJECTED ||
      ground.verificationStatus === GroundVerificationStatus.SUSPENDED
    ) {
      throw new BadRequestException('Ground is currently suspended or not approved for bookings');
    }

    let validUserId = userId;
    if (!validUserId || validUserId.trim() === '' || validUserId === 'current_user' || validUserId === 'guest') {
      const fallbackUser = await this.prisma.user.findFirst({ orderBy: { createdAt: 'desc' } });
      validUserId = fallbackUser?.id || '';
    }

    if (!validUserId) {
      throw new UnauthorizedException('User authentication required to book a ground');
    }

    let userExists = await this.prisma.user.findUnique({ where: { id: validUserId } });
    if (!userExists) {
      const fallbackUser = await this.prisma.user.findFirst({ orderBy: { createdAt: 'desc' } });
      if (fallbackUser) {
        validUserId = fallbackUser.id;
        userExists = fallbackUser;
      } else {
        throw new NotFoundException('User account not found for booking');
      }
    }

    const parseMins = (str: string) => {
      if (!str) return 0;
      const s = str.trim().toUpperCase();
      const isPM = s.endsWith('PM');
      const isAM = s.endsWith('AM');
      const clean = s.replace(/(AM|PM)/g, '').trim();
      const parts = clean.split(':');
      let hours = parseInt(parts[0], 10) || 0;
      const minutes = parseInt(parts[1] || '0', 10) || 0;
      if (isPM && hours < 12) hours += 12;
      else if (isAM && hours === 12) hours = 0;
      return hours * 60 + minutes;
    };

    const openMins = parseMins(ground.openingTime || '06:00');
    const closeMins = parseMins(ground.closingTime || '23:00');

    // Current time in IST (local timezone)
    const nowUtc = new Date();
    const nowIst = new Date(nowUtc.getTime() + 5.5 * 3600 * 1000);
    const todayStr = nowIst.toISOString().split('T')[0];
    const currentMins = nowIst.getUTCHours() * 60 + nowIst.getUTCMinutes();

    // If per-date slots specified in dto.dateSlots
    if (dto.dateSlots && dto.dateSlots.length > 0) {
      const itemsToBook = dto.dateSlots.map((ds) => {
        const dStr = (ds.bookingDate || '').split('T')[0];
        const bDate = new Date(`${dStr}T00:00:00.000Z`);
        if (isNaN(bDate.getTime())) {
          throw new BadRequestException(`Invalid bookingDate format: '${ds.bookingDate}'`);
        }

        const sMins = parseMins(ds.startTime);
        const eMins = parseMins(ds.endTime);
        if (eMins <= sMins) {
          throw new BadRequestException(`End time (${ds.endTime}) must be after start time (${ds.startTime})`);
        }

        if (sMins < openMins || eMins > closeMins) {
          throw new BadRequestException(
            `Booking time (${ds.startTime} - ${ds.endTime}) must be within ground operating hours (${ground.openingTime || '06:00'} - ${ground.closingTime || '23:00'})`,
          );
        }

        if (dStr < todayStr || (dStr === todayStr && sMins <= currentMins)) {
          throw new BadRequestException(`Cannot book a time slot in the past (${dStr} ${ds.startTime})`);
        }

        const duration = Math.max(0.5, (eMins - sMins) / 60);
        const basePrice = duration * ground.pricePerHour;
        const pFee = Math.round(basePrice * 0.02 * 100) / 100;
        const txFee = Math.round((basePrice + pFee) * 0.18 * 100) / 100;
        const total = Math.round((basePrice + pFee + txFee) * 100) / 100;

        return {
          dStr,
          bDate,
          startTime: ds.startTime,
          endTime: ds.endTime,
          sMins,
          eMins,
          totalAmount: total,
        };
      });

      const createdBookings = await this.prisma.$transaction(async (tx) => {
        const results = [];
        for (const item of itemsToBook) {
          const startWindow = new Date(`${item.dStr}T00:00:00.000Z`);
          startWindow.setHours(startWindow.getHours() - 12);
          const endWindow = new Date(`${item.dStr}T23:59:59.999Z`);
          endWindow.setHours(endWindow.getHours() + 12);

          const existingBookings = await tx.booking.findMany({
            where: {
              bookingType: 'GROUND',
              OR: [{ groundId: ground.id }, { venueName: ground.name }],
              bookingDate: { gte: startWindow, lte: endWindow },
              status: { in: ['PENDING', 'CONFIRMED'] },
            },
          });

          const dayBookings = existingBookings.filter((b) => {
            const bDateStr = b.bookingDate.toISOString().split('T')[0];
            const bLocalStr = new Date(b.bookingDate.getTime() + 5.5 * 3600 * 1000).toISOString().split('T')[0];
            return bDateStr === item.dStr || bLocalStr === item.dStr;
          });

          const isOverlap = dayBookings.some((b) => {
            const bStart = parseMins(b.startTime);
            const bEnd = parseMins(b.endTime);
            return bStart < item.eMins && bEnd > item.sMins;
          });

          if (isOverlap) {
            throw new BadRequestException(
              `Selected time slot (${item.startTime}-${item.endTime}) overlaps with an existing booking on ${item.dStr}`,
            );
          }

          const courtTitle = dto.courtName
            ? `${ground.name} (${dto.courtName}) Booking`
            : `${ground.name} Booking`;

          const b = await tx.booking.create({
            data: {
              userId: validUserId,
              groundId: ground.id,
              bookingType: 'GROUND',
              title: courtTitle,
              venueName: ground.name,
              city: ground.city,
              bookingDate: item.bDate,
              startTime: item.startTime,
              endTime: item.endTime,
              amount: item.totalAmount,
              status: 'CONFIRMED',
            },
            include: {
              user: {
                select: { id: true, name: true, email: true },
              },
            },
          });
          results.push(b);
        }
        return results;
      });

      for (const b of createdBookings) {
        await this.sendGroundBookingNotifications(ground, userExists, b);
        if (ground.ownerId) {
          await this.walletService.creditPartnerBookingEarnings({
            ownerId: ground.ownerId,
            amount: b.amount,
            bookingId: b.id,
            bookingType: 'GROUND',
            itemName: b.title || ground.name,
            customerName: userExists?.name || 'Customer',
          }).catch(() => null);
        }
      }

      return {
        message: `${createdBookings.length} ground booking(s) created successfully`,
        primaryBooking: createdBookings[0],
        bookings: createdBookings,
      };
    }

    const rawDates = (dto.bookingDates && dto.bookingDates.length > 0)
      ? dto.bookingDates
      : [dto.bookingDate || new Date().toISOString().split('T')[0]];

    const parsedDates: { dStr: string; bDate: Date }[] = [];
    for (const raw of rawDates) {
      const dStr = (raw || '').split('T')[0];
      const bDate = new Date(`${dStr}T00:00:00.000Z`);
      if (isNaN(bDate.getTime())) {
        throw new BadRequestException(`Invalid bookingDate format: '${raw}'`);
      }
      parsedDates.push({ dStr, bDate });
    }

    const startMins = parseMins(dto.startTime || '06:00');
    const endMins = parseMins(dto.endTime || '07:00');

    if (endMins <= startMins) {
      throw new BadRequestException('End time must be after start time');
    }

    if (startMins < openMins || endMins > closeMins) {
      throw new BadRequestException(
        `Booking time (${dto.startTime} - ${dto.endTime}) must be within ground operating hours (${ground.openingTime || '06:00'} - ${ground.closingTime || '23:00'})`,
      );
    }

    for (const item of parsedDates) {
      if (item.dStr < todayStr || (item.dStr === todayStr && startMins <= currentMins)) {
        throw new BadRequestException(`Cannot book a time slot in the past (${item.dStr} ${dto.startTime || '06:00 AM'})`);
      }
    }

    const duration = Math.max(0.5, (endMins - startMins) / 60);
    
    const baseSlotPrice = duration * ground.pricePerHour;
    const platformFee = Math.round(baseSlotPrice * 0.02 * 100) / 100;
    const tax = Math.round((baseSlotPrice + platformFee) * 0.18 * 100) / 100;
    const totalAmountPerDate = Math.round((baseSlotPrice + platformFee + tax) * 100) / 100;

    // Transaction to create bookings for all selected dates while checking overlap
    const createdBookings = await this.prisma.$transaction(async (tx) => {
      // Row lock on ground to cleanly serialize concurrent booking requests on the same venue
      await tx.$queryRaw`SELECT id FROM grounds WHERE id = ${ground.id} FOR UPDATE`;
      const results = [];
      for (const item of parsedDates) {
        const startWindow = new Date(`${item.dStr}T00:00:00.000Z`);
        startWindow.setHours(startWindow.getHours() - 12);
        const endWindow = new Date(`${item.dStr}T23:59:59.999Z`);
        endWindow.setHours(endWindow.getHours() + 12);

        const existingBookings = await tx.booking.findMany({
          where: {
            bookingType: 'GROUND',
            OR: [
              { groundId: ground.id },
              { venueName: ground.name },
            ],
            bookingDate: { gte: startWindow, lte: endWindow },
            status: { in: ['PENDING', 'CONFIRMED'] },
          },
        });

        const dayBookings = existingBookings.filter((b) => {
          const bDateStr = b.bookingDate.toISOString().split('T')[0];
          const bLocalStr = new Date(b.bookingDate.getTime() + 5.5 * 3600 * 1000).toISOString().split('T')[0];
          return bDateStr === item.dStr || bLocalStr === item.dStr;
        });

        const isOverlap = dayBookings.some(
          (b) => {
            const bStart = parseMins(b.startTime);
            const bEnd = parseMins(b.endTime);
            return bStart < endMins && bEnd > startMins;
          },
        );

        if (isOverlap) {
          throw new BadRequestException(
            `Selected time slot (${dto.startTime}-${dto.endTime}) overlaps with an existing booking on ${item.dStr}`,
          );
        }

        const courtTitle = dto.courtName
          ? `${ground.name} (${dto.courtName}) Booking`
          : `${ground.name} Booking`;

        const b = await tx.booking.create({
          data: {
            userId: validUserId,
            groundId: ground.id,
            bookingType: 'GROUND',
            title: courtTitle,
            venueName: ground.name,
            city: ground.city,
            bookingDate: item.bDate,
            startTime: dto.startTime || '06:00 AM',
            endTime: dto.endTime || '07:00 AM',
            amount: totalAmountPerDate,
            status: 'CONFIRMED',
          },
          include: {
            user: { select: { id: true, name: true, email: true, mobile: true } },
          },
        });
        results.push(b);
      }
      return results;
    });

    for (const b of createdBookings) {
      await this.sendGroundBookingNotifications(ground, userExists, b);
      if (ground.ownerId) {
        await this.walletService.creditPartnerBookingEarnings({
          ownerId: ground.ownerId,
          amount: b.amount,
          bookingId: b.id,
          bookingType: 'GROUND',
          itemName: b.title || ground.name,
          customerName: userExists?.name || 'Customer',
        }).catch(() => null);
      }
    }

    return {
      message: `${createdBookings.length} ground booking(s) created successfully`,
      primaryBooking: createdBookings[0],
      bookings: createdBookings,
    };
  }

  async getUserBookings(userId: string) {
    let targetUserId = userId;
    if (!targetUserId || targetUserId.trim() === '' || targetUserId === 'current_user' || targetUserId === 'guest') {
      const fallbackUser = await this.prisma.user.findFirst({
        orderBy: { createdAt: 'desc' },
      });
      targetUserId = fallbackUser?.id || '';
    }

    if (!targetUserId) {
      return [];
    }

    const userExists = await this.prisma.user.findUnique({ where: { id: targetUserId } });
    if (!userExists) {
      return [];
    }

    return this.prisma.booking.findMany({
      where: {
        userId: targetUserId,
        bookingType: 'GROUND',
      },
      include: {
        ground: true,
        user: { select: { id: true, name: true, email: true, mobile: true } },
      },
      orderBy: { bookingDate: 'desc' },
    });
  }

  async getOwnerBookings(groundId: string, ownerId: string, role: Role) {
    const ground = await this.findOne(groundId);
    if (role !== Role.ADMIN && ground.ownerId !== ownerId) {
      throw new ForbiddenException('You are not authorized to view bookings for this ground');
    }
    return this.prisma.booking.findMany({
      where: {
        bookingType: 'GROUND',
        OR: [
          { groundId: ground.id },
          { venueName: ground.name },
        ],
      },
      include: {
        user: { select: { id: true, name: true, email: true, mobile: true } },
      },
      orderBy: { bookingDate: 'desc' },
    });
  }

  async cancelBooking(userId: string, userRole: Role, bookingId: string, reason?: string) {
    const result = await this.cancellationService.cancelBooking(
      bookingId,
      userId,
      userRole,
      reason || 'Cancelled via grounds booking interface',
    );
    return result.booking;
  }

  async deleteBooking(bookingId: string) {
    const booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
    });

    if (booking) {
      await this.prisma.booking.delete({
        where: { id: bookingId },
      });
      return { message: 'Booking deleted successfully' };
    }

    const membership = await this.prisma.academyMembership.findUnique({
      where: { id: bookingId },
    });

    if (membership) {
      await this.prisma.academyMembership.delete({
        where: { id: bookingId },
      });
      return { message: 'Academy booking deleted successfully' };
    }

    const coachBooking = await this.prisma.coachBooking.findUnique({
      where: { id: bookingId },
    });

    if (coachBooking) {
      await this.prisma.coachBooking.delete({
        where: { id: bookingId },
      });
      return { message: 'Coach booking deleted successfully' };
    }

    return { message: 'Booking already deleted or not found', success: true };
  }

  async getResources(groundId: string) {
    const ground = await this.findOne(groundId);
    return [
      {
        id: `res_${ground.id}_main`,
        venueId: ground.id,
        name: `${ground.name} - Main Turf`,
        sportId: 'cricket',
        resourceType: ground.groundType === 'INDOOR' ? 'INDOOR' : 'OUTDOOR',
        capacity: 22,
        description: 'Primary competition-standard turf/court',
        isActive: ground.isActive,
        hourlyPriceInPaise: Math.round(ground.pricePerHour * 100),
      },
      {
        id: `res_${ground.id}_sub`,
        venueId: ground.id,
        name: `${ground.name} - Practice Net`,
        sportId: 'badminton',
        resourceType: 'INDOOR',
        capacity: 6,
        description: 'Practice net / box court',
        isActive: ground.isActive,
        hourlyPriceInPaise: Math.round(ground.pricePerHour * 70),
      },
    ];
  }

  async getCancellationPolicy(groundId: string) {
    await this.findOne(groundId);
    if (this.venueCancellationPolicies.has(groundId)) {
      return this.venueCancellationPolicies.get(groundId);
    }
    return {
      id: `pol_${groundId}`,
      venueId: groundId,
      tier1Hours: 24,
      tier1RefundPercentage: 100.0,
      tier2Hours: 12,
      tier2RefundPercentage: 50.0,
      tier3Hours: 0,
      tier3RefundPercentage: 0.0,
      minimumCancellationHours: 12,
      refundPercentage: 100.0,
      allowCancellation: true,
      allowReschedule: true,
      description:
        'Cancellations at least 24 hours prior receive 100% refund. Cancellations between 12 and 24 hours receive 50% refund. Cancellations less than 12 hours prior receive 0% refund.',
    };
  }

  async updateCancellationPolicy(groundId: string, dto: any, ownerId?: string, userRole?: string) {
    const ground = await this.findOne(groundId);
    const isAdmin = userRole === 'ADMIN' || userRole === Role.ADMIN;
    const isOwner = !!(ground.ownerId && ground.ownerId === ownerId);
    if (!isAdmin && !isOwner && ground.ownerId) {
      throw new ForbiddenException('Only the venue owner or an admin can update this booking policy.');
    }

    const current = await this.getCancellationPolicy(groundId);
    const updated = {
      ...current,
      ...dto,
      id: `pol_${groundId}`,
      venueId: groundId,
    };
    this.venueCancellationPolicies.set(groundId, updated);
    return updated;
  }

  async getEquipments(groundId: string) {
    await this.findOne(groundId);
    return [
      {
        id: 'eq_cricket_bat',
        venueId: groundId,
        name: 'English Willow Cricket Bat',
        pricePerSessionInPaise: 15000,
        availableCount: 5,
      },
      {
        id: 'eq_badminton_racket',
        venueId: groundId,
        name: 'Yonex Badminton Racket',
        pricePerSessionInPaise: 8000,
        availableCount: 8,
      },
      {
        id: 'eq_football',
        venueId: groundId,
        name: 'Match Football (Size 5)',
        pricePerSessionInPaise: 5000,
        availableCount: 10,
      },
    ];
  }

  async getReviews(groundId: string) {
    await this.findOne(groundId);
    return [
      {
        id: 'rev_1',
        venueId: groundId,
        userId: 'u_1',
        userName: 'Aarav Mehta',
        rating: 4.9,
        comment: 'Top quality turf and excellent floodlights! Booking process was seamless.',
        createdAt: new Date().toISOString(),
        isVerifiedBooking: true,
      },
      {
        id: 'rev_2',
        venueId: groundId,
        userId: 'u_2',
        userName: 'Rohan Sharma',
        rating: 4.7,
        comment: 'Well maintained facility with ample parking.',
        createdAt: new Date().toISOString(),
        isVerifiedBooking: true,
      },
    ];
  }
}

