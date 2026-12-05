import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  UnauthorizedException,
  ServiceUnavailableException,
  Logger,
  Optional,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateGroundDto } from './dto/create-ground.dto';
import { UpdateGroundDto } from './dto/update-ground.dto';
import { CreateGroundBookingDto } from './dto/create-ground-booking.dto';
import { CreateGroundReservationDto } from './dto/create-ground-reservation.dto';
import { NotificationsService } from '../notifications/notifications.service';
import {
  GroundVerificationStatus,
  Role,
  TransactionStatus,
  TransactionType,
  WalletTransactionCategory,
} from '@prisma/client';
import type { Prisma } from '@prisma/client';
import { CancellationRefundService } from '../cancellation/cancellation-refund.service';
import { WalletService } from '../wallet/wallet.service';
import { LocationsService } from '../locations/locations.service';

type GroundReservationSlot = {
  bookingDate: string;
  startTime: string;
  endTime: string;
};

type GroundBookingWithUser = Prisma.BookingGetPayload<{
  include: {
    user: {
      select: { id: true; name: true; email: true; mobile: true };
    };
  };
}>;

@Injectable()
export class GroundsService {
  private readonly logger = new Logger(GroundsService.name);
  private readonly venueCancellationPolicies = new Map<string, any>();

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
    private readonly cancellationService: CancellationRefundService,
    private readonly walletService: WalletService,
    @Optional() private readonly locationsService?: LocationsService,
  ) {}

  private parseTimeMinutes(value: string): number {
    const match = /^(\d{1,2}):(\d{2})\s*(AM|PM)?$/i.exec(value.trim());
    if (!match) throw new BadRequestException(`Invalid time: '${value}'`);

    let hours = Number(match[1]);
    const minutes = Number(match[2]);
    const suffix = match[3]?.toUpperCase();
    if (minutes > 59 || (suffix && (hours < 1 || hours > 12)) || (!suffix && hours > 23)) {
      throw new BadRequestException(`Invalid time: '${value}'`);
    }
    if (suffix) hours = (hours % 12) + (suffix === 'PM' ? 12 : 0);
    return hours * 60 + minutes;
  }

  private formatTimeMinutes(minutes: number): string {
    return `${Math.floor(minutes / 60).toString().padStart(2, '0')}:${(minutes % 60).toString().padStart(2, '0')}`;
  }

  private normalizeReservationSlots(slots: GroundReservationSlot[]): GroundReservationSlot[] {
    return slots.map((slot) => {
      const bookingDate = (slot.bookingDate || '').split('T')[0];
      const date = new Date(`${bookingDate}T00:00:00.000Z`);
      if (!Number.isFinite(date.getTime()) || date.toISOString().slice(0, 10) !== bookingDate) {
        throw new BadRequestException(`Invalid booking date: '${slot.bookingDate}'`);
      }

      const startMins = this.parseTimeMinutes(slot.startTime);
      const endMins = this.parseTimeMinutes(slot.endTime);
      if (endMins <= startMins) throw new BadRequestException('End time must be after start time');

      return {
        bookingDate,
        startTime: this.formatTimeMinutes(startMins),
        endTime: this.formatTimeMinutes(endMins),
      };
    }).sort((a, b) =>
      a.bookingDate.localeCompare(b.bookingDate) ||
      a.startTime.localeCompare(b.startTime),
    );
  }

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

    let grounds = await this.prisma.ground.findMany({
      where,
      orderBy: { createdAt: 'desc' },
    });

    if (query?.search && query.search.trim().length > 0) {
      const terms = query.search
        .trim()
        .toLowerCase()
        .split(/[\s,]+/)
        .filter(Boolean);
      grounds = grounds.filter((g) => {
        const sportsText = Array.isArray(g.sports)
          ? (g.sports as unknown[]).map((s) => String(s)).join(' ')
          : String(g.sports || '');
        const haystack = [
          g.name,
          g.address,
          g.city,
          g.state,
          g.groundType,
          g.description,
          sportsText,
        ]
          .filter(Boolean)
          .join(' ')
          .toLowerCase();
        return terms.every((t) => haystack.includes(t));
      });
    }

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
      const radius = query.radius ?? 25;
      if (
        !Number.isFinite(lat) ||
        !Number.isFinite(lng) ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180 ||
        !Number.isFinite(radius) ||
        radius < 0
      ) {
        throw new BadRequestException('Invalid location or search radius');
      }

      grounds = grounds.filter((g) => {
        if (g.latitude !== null && g.longitude !== null) {
          const dist = this.calculateDistanceKm(lat, lng, g.latitude, g.longitude);
          return dist <= radius;
        }
        return false;
      });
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

  private getHourPrice(ground: any, dateStr: string, hour: number): number {
    const weekday = new Date(`${dateStr}T00:00:00.000Z`).getUTCDay();
    const weekendRate = (weekday === 0 || weekday === 6) && ground.weekendPrice != null
      ? ground.weekendPrice
      : ground.pricePerHour;
    return hour >= 18 && hour < 22 && ground.peakHourPrice != null
      ? ground.peakHourPrice
      : weekendRate;
  }

  private calculateGroundBaseAmount(
    ground: any,
    dateStr: string,
    startMins: number,
    endMins: number,
  ): number {
    let baseAmount = 0;
    for (let minute = startMins; minute < endMins;) {
      const hour = Math.floor(minute / 60);
      const segmentEnd = Math.min(endMins, (hour + 1) * 60);
      baseAmount += this.getHourPrice(ground, dateStr, hour) * (segmentEnd - minute) / 60;
      minute = segmentEnd;
    }

    return Math.round(baseAmount * 100) / 100;
  }

  private calculateGroundAmount(ground: any, dateStr: string, startMins: number, endMins: number): number {
    const base = this.calculateGroundBaseAmount(ground, dateStr, startMins, endMins);
    const platformFee = Math.round(base * 0.02 * 100) / 100;
    const tax = Math.round((base + platformFee) * 0.18 * 100) / 100;
    return Math.round((base + platformFee + tax) * 100) / 100;
  }

  private async verifyGroundBookingPayment(
    tx: any,
    userId: string,
    reservationId: string,
    paymentId: string,
  ) {
    const payment = await tx.walletTransaction.findUnique({ where: { id: paymentId } });
    if (
      !payment ||
      payment.userId !== userId ||
      payment.type !== TransactionType.DEBIT ||
      payment.category !== WalletTransactionCategory.BOOKING_PAYMENT ||
      payment.status !== TransactionStatus.SUCCESS ||
      !['GROUND_BOOKING', 'GROUND_RESERVATION'].includes(payment.referenceType || '') ||
      payment.referenceId !== reservationId
    ) {
      throw new BadRequestException('A matching successful wallet payment is required');
    }

    if (await tx.booking.findUnique({ where: { paymentId } })) {
      throw new BadRequestException('This payment has already been used for a booking');
    }
    return payment;
  }

  private async refundFailedGroundBooking(
    userId: string,
    groundId: string,
    reservationId: string,
    paymentId: string,
    amountPaise: number,
  ): Promise<boolean> {
    const claimed = await this.prisma.$transaction((tx) =>
      tx.groundBookingReservation.updateMany({
        where: {
          id: reservationId,
          userId,
          groundId,
          status: { in: ['HELD', 'PAID_PENDING_CONFIRMATION', 'REFUND_PENDING'] },
        },
        data: { status: 'REFUND_PENDING' },
      }),
    );
    if (claimed.count !== 1) return false;

    try {
      await this.walletService.processRefundToWallet(
        userId,
        reservationId,
        amountPaise,
        'Ground booking could not be completed',
      );
    } catch (error) {
      this.logger.error(
        `Failed to refund ground booking payment ${paymentId}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
      throw new ServiceUnavailableException(
        `The booking could not be completed and the refund is pending. Contact support with payment ID ${paymentId}.`,
      );
    }

    await this.prisma.groundBookingReservation.updateMany({
      where: { id: reservationId, status: 'REFUND_PENDING' },
      data: { status: 'REFUNDED' },
    });
    return true;
  }

  private async verifyGroundBookingReservation(
    tx: any,
    userId: string,
    groundId: string,
    resourceId: string,
    reservationId: string,
    amountPaise: number,
    requestedSlots: GroundReservationSlot[],
  ) {
    const reservation = await tx.groundBookingReservation.findUnique({
      where: { id: reservationId },
    });
    const isHeldOrPaid =
      reservation?.status === 'HELD' ||
      reservation?.status === 'PAID_PENDING_CONFIRMATION';
    const isExpiredHeld =
      reservation?.status === 'HELD' && reservation.expiresAt <= new Date();

    if (
      !reservation ||
      reservation.userId !== userId ||
      reservation.groundId !== groundId ||
      reservation.resourceId !== resourceId ||
      !isHeldOrPaid ||
      isExpiredHeld ||
      reservation.totalAmountPaise !== amountPaise ||
      JSON.stringify(this.normalizeReservationSlots(reservation.slots as GroundReservationSlot[])) !==
        JSON.stringify(this.normalizeReservationSlots(requestedSlots))
    ) {
      throw new BadRequestException('The slot reservation is invalid or expired');
    }

    return reservation;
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

    const isAdmin = userRole === Role.ADMIN || userRole === 'ADMIN';
    const effectiveOwnerId = isAdmin
      ? data.ownerId || null
      : ownerId || null;
    if (effectiveOwnerId) {
      const owner = await this.prisma.user.findUnique({
        where: { id: effectiveOwnerId },
        select: { id: true, role: true },
      });
      if (!owner || owner.role !== Role.GROUND_OWNER) {
        throw new BadRequestException('Ground owner must be an existing GROUND_OWNER account');
      }
    }

    if (data.googlePlaceId) {
      const existingGround = await this.prisma.ground.findUnique({
        where: { googlePlaceId: data.googlePlaceId },
        select: { id: true, name: true },
      });
      if (existingGround) {
        throw new BadRequestException(`This Google place is already in the ground registry as "${existingGround.name}"`);
      }
    }
    const initialStatus = isAdmin
      ? GroundVerificationStatus.VERIFIED
      : GroundVerificationStatus.PENDING_VERIFICATION;
    const isVerifiedBool = isAdmin;

    const coords = await this.resolveCoordinates(data.address, data.city, data.latitude, data.longitude);

    return this.prisma.ground.create({
      data: {
        name: data.name,
        slug,
        googlePlaceId: data.googlePlaceId || null,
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
    if (!ground.ownerId || ground.ownerId !== ownerId) {
      throw new ForbiddenException('Only the assigned ground owner can resubmit this ground');
    }

    return this.prisma.ground.update({
      where: { id },
      data: {
        verificationStatus: GroundVerificationStatus.PENDING_VERIFICATION,
        rejectionReason: null,
      },
    });
  }

  async update(id: string, data: UpdateGroundDto, ownerId?: string, userRole?: Role | string) {
    const ground = await this.findOne(id);

    const isAdmin = userRole === Role.ADMIN || userRole === 'ADMIN';
    const isOwner = !!(ground.ownerId && ground.ownerId === ownerId);
    const isAuthorized = isAdmin || isOwner;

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

    const updateData: Prisma.GroundUpdateInput = {};
    if (data.name !== undefined) updateData.name = data.name;
    if (data.city !== undefined) updateData.city = data.city;
    if (data.state !== undefined) updateData.state = data.state;
    if (data.country !== undefined) updateData.country = data.country;
    if (data.address !== undefined) {
      updateData.address = data.address.replace(/^[\s,]+|[\s,]+$/g, '').trim();
    }
    if (resolvedCoords) {
      updateData.latitude = resolvedCoords.latitude;
      updateData.longitude = resolvedCoords.longitude;
    }
    if (data.groundType !== undefined) {
      updateData.groundType = data.groundType.toUpperCase();
    }
    if (data.sports !== undefined) updateData.sports = data.sports;
    if (data.pricePerHour !== undefined) updateData.pricePerHour = data.pricePerHour;
    if (data.weekendPrice !== undefined) updateData.weekendPrice = data.weekendPrice;
    if (data.peakHourPrice !== undefined) updateData.peakHourPrice = data.peakHourPrice;
    if (data.openingTime !== undefined) updateData.openingTime = data.openingTime;
    if (data.closingTime !== undefined) updateData.closingTime = data.closingTime;
    if (data.availableDays !== undefined) updateData.availableDays = data.availableDays;
    if (data.contactPhone !== undefined) updateData.contactPhone = data.contactPhone;
    if (data.contactEmail !== undefined) updateData.contactEmail = data.contactEmail;
    if (data.description !== undefined) updateData.description = data.description;
    if (data.facilities !== undefined) updateData.facilities = data.facilities;
    if (data.images !== undefined) updateData.images = data.images;
    if (data.isActive !== undefined) updateData.isActive = data.isActive;
    if (isAdmin && data.ownerId !== undefined) {
      if (data.ownerId) {
        const owner = await this.prisma.user.findUnique({
          where: { id: data.ownerId },
          select: { role: true },
        });
        if (owner?.role !== Role.GROUND_OWNER) {
          throw new BadRequestException('Ground owner must be an existing GROUND_OWNER account');
        }
      }
      updateData.owner = data.ownerId
        ? { connect: { id: data.ownerId } }
        : { disconnect: true };
    }

    return this.prisma.ground.update({
      where: { id },
      data: updateData,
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
    if (!Number.isFinite(new Date(`${dStr}T00:00:00.000Z`).getTime())) {
      throw new BadRequestException('Invalid booking date');
    }
    if (resourceId && resourceId !== `res_${ground.id}_main`) {
      throw new BadRequestException('Unknown ground resource');
    }
    const startWindow = new Date(`${dStr}T00:00:00.000Z`);
    startWindow.setHours(startWindow.getHours() - 12);
    const endWindow = new Date(`${dStr}T23:59:59.999Z`);
    endWindow.setHours(endWindow.getHours() + 12);

    const existingBookings = await this.prisma.booking.findMany({
      where: {
        bookingType: 'GROUND',
        AND: [
          { OR: [{ groundId: ground.id }, { groundId: null, venueName: ground.name }] },
          ...(resourceId ? [{ OR: [{ resourceId }, { resourceId: null }] }] : []),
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
    const activeReservations = await this.prisma.groundBookingReservation.findMany({
      where: {
        groundId: ground.id,
        resourceId: resourceId || `res_${ground.id}_main`,
        status: 'HELD',
        expiresAt: { gt: new Date() },
      },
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
      }) || activeReservations.some((reservation) =>
        (reservation.slots as GroundReservationSlot[]).some((reserved) =>
          reserved.bookingDate === dStr &&
          parseMins(reserved.startTime) < slotEndMins &&
          parseMins(reserved.endTime) > slotStartMins,
        ),
      );

      const isPast = isPastDate || (isToday && slotStartMins <= currentMins);
      const isAvailable = !isBooked && !isPast;

      const price = this.getHourPrice(ground, dStr, hour);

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

  async createReservation(userId: string, groundId: string, dto: CreateGroundReservationDto) {
    const ground = await this.findOne(groundId);
    if (!ground.isActive || ground.verificationStatus !== GroundVerificationStatus.VERIFIED) {
      throw new BadRequestException('Ground is not available for bookings');
    }
    if (dto.resourceId !== `res_${ground.id}_main`) {
      throw new BadRequestException('Unknown ground resource');
    }
    if (!await this.prisma.user.findUnique({ where: { id: userId } })) {
      throw new NotFoundException('User account not found');
    }

    const slots = this.normalizeReservationSlots(dto.slots);
    if (slots.length > 30) throw new BadRequestException('A reservation may contain at most 30 slots');

    const openMins = this.parseTimeMinutes(ground.openingTime || '06:00');
    const closeMins = this.parseTimeMinutes(ground.closingTime || '23:00');
    const nowUtc = new Date();
    const nowIst = new Date(nowUtc.getTime() + 5.5 * 3600 * 1000);
    const todayStr = nowIst.toISOString().slice(0, 10);
    const currentMins = nowIst.getUTCHours() * 60 + nowIst.getUTCMinutes();

    for (let index = 0; index < slots.length; index++) {
      const slot = slots[index];
      const startMins = this.parseTimeMinutes(slot.startTime);
      const endMins = this.parseTimeMinutes(slot.endTime);
      if (startMins < openMins || endMins > closeMins) {
        throw new BadRequestException('Reservation must be within ground operating hours');
      }
      if (slot.bookingDate < todayStr || (slot.bookingDate === todayStr && startMins <= currentMins)) {
        throw new BadRequestException('Cannot reserve a slot in the past');
      }
      if (
        index > 0 &&
        slots[index - 1].bookingDate === slot.bookingDate &&
        this.parseTimeMinutes(slots[index - 1].endTime) > startMins
      ) {
        throw new BadRequestException('Reservation slots cannot overlap');
      }
    }

    const totalAmountPaise = slots.reduce((sum, slot) => {
      const amount = this.calculateGroundAmount(
        ground,
        slot.bookingDate,
        this.parseTimeMinutes(slot.startTime),
        this.parseTimeMinutes(slot.endTime),
      );
      return sum + Math.round(amount * 100);
    }, 0);

    return this.prisma.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM grounds WHERE id = ${ground.id} FOR UPDATE`;
      const now = new Date();
      await tx.groundBookingReservation.deleteMany({
        where: { groundId: ground.id, status: 'HELD', expiresAt: { lte: now } },
      });

      const heldReservations = await tx.groundBookingReservation.findMany({
        where: {
          groundId: ground.id,
          resourceId: dto.resourceId,
          status: 'HELD',
          expiresAt: { gt: now },
        },
      });

      for (const slot of slots) {
        const startMins = this.parseTimeMinutes(slot.startTime);
        const endMins = this.parseTimeMinutes(slot.endTime);
        const startWindow = new Date(`${slot.bookingDate}T00:00:00.000Z`);
        startWindow.setHours(startWindow.getHours() - 12);
        const endWindow = new Date(`${slot.bookingDate}T23:59:59.999Z`);
        endWindow.setHours(endWindow.getHours() + 12);

        const bookings = await tx.booking.findMany({
          where: {
            bookingType: 'GROUND',
            AND: [
              { OR: [{ groundId: ground.id }, { groundId: null, venueName: ground.name }] },
              { OR: [{ resourceId: dto.resourceId }, { resourceId: null }] },
            ],
            bookingDate: { gte: startWindow, lte: endWindow },
            status: { in: ['PENDING', 'CONFIRMED'] },
          },
        });
        const booked = bookings.some((booking) => {
          const date = booking.bookingDate.toISOString().slice(0, 10);
          const localDate = new Date(booking.bookingDate.getTime() + 5.5 * 3600 * 1000)
            .toISOString()
            .slice(0, 10);
          return (
            (date === slot.bookingDate || localDate === slot.bookingDate) &&
            this.parseTimeMinutes(booking.startTime) < endMins &&
            this.parseTimeMinutes(booking.endTime) > startMins
          );
        });
        const held = heldReservations.some((reservation) =>
          (reservation.slots as GroundReservationSlot[]).some((reserved) =>
            reserved.bookingDate === slot.bookingDate &&
            this.parseTimeMinutes(reserved.startTime) < endMins &&
            this.parseTimeMinutes(reserved.endTime) > startMins,
          ),
        );
        if (booked || held) {
          throw new BadRequestException(`Selected slot on ${slot.bookingDate} is no longer available`);
        }
      }

      return tx.groundBookingReservation.create({
        data: {
          userId,
          groundId: ground.id,
          resourceId: dto.resourceId,
          slots,
          totalAmountPaise,
          expiresAt: new Date(now.getTime() + 10 * 60 * 1000),
        },
      });
    });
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
    } catch (error) {
      this.logger.warn(
        `Failed to send ground booking notifications for ${booking.id}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
    }
  }

  async createBooking(userId: string, groundId: string, dto: CreateGroundBookingDto) {
    const ground = await this.findOne(groundId);

    if (!ground.isActive) {
      throw new BadRequestException('Ground is currently inactive and cannot be booked');
    }

    if (ground.verificationStatus !== GroundVerificationStatus.VERIFIED) {
      throw new BadRequestException('Ground is not approved for bookings');
    }

    if (
      !userId ||
      userId.trim() === '' ||
      userId === 'current_user' ||
      userId === 'guest'
    ) {
      throw new UnauthorizedException('User authentication required to book a ground');
    }

    const validUserId = userId;
    const resourceId = dto.resourceId || `res_${ground.id}_main`;
    if (resourceId !== `res_${ground.id}_main`) {
      throw new BadRequestException('Unknown ground resource');
    }
    const userExists = await this.prisma.user.findUnique({ where: { id: validUserId } });
    if (!userExists) {
      throw new NotFoundException('User account not found for booking');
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

        const total = this.calculateGroundAmount(ground, dStr, sMins, eMins);
        const baseAmountPaise = Math.round(
          this.calculateGroundBaseAmount(ground, dStr, sMins, eMins) * 100,
        );

        return {
          dStr,
          bDate,
          startTime: ds.startTime,
          endTime: ds.endTime,
          sMins,
          eMins,
          totalAmount: total,
          baseAmountPaise,
        };
      });

      const expectedPaymentAmountPaise = itemsToBook.reduce(
        (sum, item) => sum + Math.round(item.totalAmount * 100),
        0,
      );
      let paymentVerified = false;
      let paymentAmountPaise = 0;
      let createdBookings: any[];
      try {
        createdBookings = await this.prisma.$transaction(async (tx) => {
        await tx.$queryRaw`SELECT id FROM grounds WHERE id = ${ground.id} FOR UPDATE`;
        const payment = await this.verifyGroundBookingPayment(
          tx,
          validUserId,
          dto.reservationId,
          dto.paymentId,
        );
        paymentAmountPaise = payment.amountPaise ?? Math.round(payment.amount * 100);
        paymentVerified = true;
        if (paymentAmountPaise !== expectedPaymentAmountPaise) {
          throw new BadRequestException('Payment amount does not match the booking total');
        }
        const reservation = await this.verifyGroundBookingReservation(
          tx,
          validUserId,
          ground.id,
          resourceId,
          dto.reservationId,
          expectedPaymentAmountPaise,
          itemsToBook.map((item) => ({
            bookingDate: item.dStr,
            startTime: item.startTime,
            endTime: item.endTime,
          })),
        );

        const results: GroundBookingWithUser[] = [];
        for (const item of itemsToBook) {
          const startWindow = new Date(`${item.dStr}T00:00:00.000Z`);
          startWindow.setHours(startWindow.getHours() - 12);
          const endWindow = new Date(`${item.dStr}T23:59:59.999Z`);
          endWindow.setHours(endWindow.getHours() + 12);

          const existingBookings = await tx.booking.findMany({
            where: {
              bookingType: 'GROUND',
              AND: [
                { OR: [{ groundId: ground.id }, { groundId: null, venueName: ground.name }] },
                { OR: [{ resourceId }, { resourceId: null }] },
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
              resourceId,
              paymentId: results.length === 0 ? dto.paymentId : null,
              reservationId: reservation.id,
              bookingType: 'GROUND',
              title: courtTitle,
              venueName: ground.name,
              city: ground.city,
              bookingDate: item.bDate,
              startTime: item.startTime,
              endTime: item.endTime,
              amount: item.totalAmount,
              groundBaseAmountPaise: item.baseAmountPaise,
              status: 'CONFIRMED',
            },
            include: {
              user: {
                select: { id: true, name: true, email: true, mobile: true },
              },
            },
          });
          results.push(b);
        }
        await tx.groundBookingReservation.update({
          where: { id: reservation.id },
          data: { status: 'CONSUMED' },
        });
        return results;
        });
      } catch (error) {
        if (paymentVerified) {
          await this.refundFailedGroundBooking(
              validUserId,
              ground.id,
              dto.reservationId,
              dto.paymentId,
              paymentAmountPaise,
            );
        }
        throw error;
      }

      for (const b of createdBookings) {
        await this.sendGroundBookingNotifications(ground, userExists, b);
        if (ground.ownerId) {
          await this.walletService.creditPartnerBookingEarnings({
            ownerId: ground.ownerId,
            amount:
              (b.groundBaseAmountPaise ?? Math.round(b.amount * 100)) / 100,
            bookingId: b.id,
            bookingType: 'GROUND',
            itemName: b.title || ground.name,
            customerName: userExists?.name || 'Customer',
          }).catch((error) => {
            this.logger.error(
              `Failed to credit ground booking earnings for ${b.id}: ${
                error instanceof Error ? error.message : String(error)
              }`,
            );
          });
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

    const baseAmountsPaiseByDate = parsedDates.map((item) =>
      Math.round(
        this.calculateGroundBaseAmount(ground, item.dStr, startMins, endMins) *
          100,
      ),
    );
    const amountsByDate = parsedDates.map((item) =>
      this.calculateGroundAmount(ground, item.dStr, startMins, endMins),
    );
    const expectedPaymentAmountPaise = amountsByDate.reduce(
      (sum, amount) => sum + Math.round(amount * 100),
      0,
    );
    let paymentVerified = false;
    let paymentAmountPaise = 0;
    let createdBookings: any[];

    // Transaction to create bookings for all selected dates while checking overlap
    try {
      createdBookings = await this.prisma.$transaction(async (tx) => {
      // Row lock on ground to cleanly serialize concurrent booking requests on the same venue
      await tx.$queryRaw`SELECT id FROM grounds WHERE id = ${ground.id} FOR UPDATE`;
      const payment = await this.verifyGroundBookingPayment(
        tx,
        validUserId,
        dto.reservationId,
        dto.paymentId,
      );
      paymentAmountPaise = payment.amountPaise ?? Math.round(payment.amount * 100);
      paymentVerified = true;
      if (paymentAmountPaise !== expectedPaymentAmountPaise) {
        throw new BadRequestException('Payment amount does not match the booking total');
      }
      const reservation = await this.verifyGroundBookingReservation(
        tx,
        validUserId,
        ground.id,
        resourceId,
        dto.reservationId,
        expectedPaymentAmountPaise,
        parsedDates.map((item) => ({
          bookingDate: item.dStr,
          startTime: dto.startTime || '06:00',
          endTime: dto.endTime || '07:00',
        })),
      );
      const results: GroundBookingWithUser[] = [];
      for (const [index, item] of parsedDates.entries()) {
        const startWindow = new Date(`${item.dStr}T00:00:00.000Z`);
        startWindow.setHours(startWindow.getHours() - 12);
        const endWindow = new Date(`${item.dStr}T23:59:59.999Z`);
        endWindow.setHours(endWindow.getHours() + 12);

        const existingBookings = await tx.booking.findMany({
          where: {
            bookingType: 'GROUND',
            AND: [
              { OR: [{ groundId: ground.id }, { groundId: null, venueName: ground.name }] },
              { OR: [{ resourceId }, { resourceId: null }] },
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
            resourceId,
            paymentId: index === 0 ? dto.paymentId : null,
            reservationId: reservation.id,
            bookingType: 'GROUND',
            title: courtTitle,
            venueName: ground.name,
            city: ground.city,
            bookingDate: item.bDate,
            startTime: dto.startTime || '06:00 AM',
            endTime: dto.endTime || '07:00 AM',
            amount: amountsByDate[index],
            groundBaseAmountPaise: baseAmountsPaiseByDate[index],
            status: 'CONFIRMED',
          },
          include: {
            user: { select: { id: true, name: true, email: true, mobile: true } },
          },
        });
        results.push(b);
      }
      await tx.groundBookingReservation.update({
        where: { id: reservation.id },
        data: { status: 'CONSUMED' },
      });
      return results;
      });
    } catch (error) {
      if (paymentVerified) {
        await this.refundFailedGroundBooking(
            validUserId,
            ground.id,
            dto.reservationId,
            dto.paymentId,
            paymentAmountPaise,
          );
      }
      throw error;
    }

    for (const b of createdBookings) {
      await this.sendGroundBookingNotifications(ground, userExists, b);
      if (ground.ownerId) {
        await this.walletService.creditPartnerBookingEarnings({
          ownerId: ground.ownerId,
          amount:
            (b.groundBaseAmountPaise ?? Math.round(b.amount * 100)) / 100,
          bookingId: b.id,
          bookingType: 'GROUND',
          itemName: b.title || ground.name,
          customerName: userExists?.name || 'Customer',
        }).catch((error) => {
          this.logger.error(
            `Failed to credit ground booking earnings for ${b.id}: ${
              error instanceof Error ? error.message : String(error)
            }`,
          );
        });
      }
    }

    return {
      message: `${createdBookings.length} ground booking(s) created successfully`,
      primaryBooking: createdBookings[0],
      bookings: createdBookings,
    };
  }

  async getUserBookings(userId: string) {
    if (
      !userId ||
      userId.trim() === '' ||
      userId === 'current_user' ||
      userId === 'guest'
    ) {
      throw new UnauthorizedException('User authentication required to view bookings');
    }

    const userExists = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!userExists) {
      throw new NotFoundException('User account not found');
    }

    return this.prisma.booking.findMany({
      where: {
        userId,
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
        name: ground.name,
        sportId: 'cricket',
        resourceType: ground.groundType === 'INDOOR' ? 'INDOOR' : 'OUTDOOR',
        description: '',
        isActive: ground.isActive,
        hourlyPriceInPaise: Math.round(ground.pricePerHour * 100),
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
    if (!isAdmin && !isOwner) {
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
    return [];
  }

  async getReviews(groundId: string) {
    await this.findOne(groundId);
    return [];
  }
}

