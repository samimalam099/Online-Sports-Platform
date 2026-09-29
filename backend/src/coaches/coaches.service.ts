import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateCoachDto } from './dto/update-coach.dto';
import { CoachFilterDto } from './dto/coach-filter.dto';
import { CreateCoachAvailabilityDto } from './dto/coach-availability.dto';
import { CreateCoachBookingDto } from './dto/create-coach-booking.dto';
import { CreateCoachReviewDto } from './dto/create-coach-review.dto';
import { CreateCoachPricingDto } from './dto/create-coach-pricing.dto';
import { CreateCoachProfileDto } from './dto/create-coach-profile.dto';
import { Prisma, CoachMode, CoachBookingStatus, VerificationStatus, Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

@Injectable()
export class CoachesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(filter: CoachFilterDto, isAdmin: boolean = false) {
    const page = Math.max(1, parseInt(filter.page || '1', 10) || 1);
    const rawLimit = parseInt(filter.limit || '20', 10) || 20;
    const limit = Math.min(100, Math.max(1, rawLimit));
    const skip = (page - 1) * limit;

    const where: Prisma.CoachProfileWhereInput = {};

    if (filter.verified) {
      const v = String(filter.verified).toUpperCase();
      if (v === 'TRUE' || v === 'VERIFIED' || v === 'APPROVED') {
        where.verificationStatus = 'VERIFIED';
      } else if (v === 'PENDING') {
        where.verificationStatus = 'PENDING';
      } else if (v === 'REJECTED') {
        where.verificationStatus = 'REJECTED';
      }
    } else if (!isAdmin) {
      // By default for public discovery only, show ONLY VERIFIED coaches
      where.verificationStatus = 'VERIFIED';
    }

    if (filter.isAvailable === 'true') {
      where.isAvailable = true;
    } else if (filter.isAvailable === 'false') {
      where.isAvailable = false;
    } else if (!isAdmin && filter.isAvailable === undefined) {
      where.isAvailable = true;
    }

    if (filter.city) where.city = { contains: filter.city };
    if (filter.state) where.state = { contains: filter.state };
    if (filter.sportId) where.sportId = filter.sportId;
    if (filter.mode) where.mode = filter.mode as CoachMode;

    if (filter.minExperience) {
      where.experienceYears = { gte: Number(filter.minExperience) };
    }

    if (filter.search) {
      where.OR = [
        { specialization: { contains: filter.search } },
        { bio: { contains: filter.search } },
        { user: { name: { contains: filter.search } } },
        { city: { contains: filter.search } },
        { sport: { name: { contains: filter.search } } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.coachProfile.findMany({
        where,
        skip,
        take: limit,
        include: {
          user: {
            select: { id: true, name: true, email: true, mobile: true },
          },
          sport: true,
          academies: {
            where: { status: 'ACTIVE' },
            include: { academy: { select: { id: true, academyName: true } } },
          },
          pricingPlans: {
            where: { isActive: true },
          },
        },
        orderBy: { experienceYears: 'desc' },
      }),
      this.prisma.coachProfile.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limit) || 1;

    return {
      data,
      meta: { page, limit, total, totalPages },
    };
  }

  async findOne(idOrUserId: string) {
    const coach = await this.prisma.coachProfile.findFirst({
      where: {
        OR: [{ id: idOrUserId }, { userId: idOrUserId }],
      },
      include: {
        user: { select: { id: true, name: true, email: true, mobile: true } },
        sport: true,
        academies: {
          where: { status: 'ACTIVE' },
          include: { academy: true },
        },
        sessions: {
          where: { isActive: true },
          include: { sport: true, academy: true },
        },
        availabilitySlots: {
          where: { isAvailable: true },
        },
        pricingPlans: {
          where: { isActive: true },
        },
        reviews: {
          include: {
            player: { select: { id: true, name: true } },
          },
          orderBy: { createdAt: 'desc' },
          take: 20,
        },
      },
    });

    if (!coach) {
      throw new NotFoundException(`Coach profile not found for '${idOrUserId}'`);
    }

    return coach;
  }

  async createCoachProfile(dto: CreateCoachProfileDto) {
    let userId = dto.userId;

    if (!userId) {
      if (dto.email) {
        const existingUser = await this.prisma.user.findUnique({
          where: { email: dto.email },
        });
        if (existingUser) {
          userId = existingUser.id;
        }
      }

      if (!userId) {
        const salt = await bcrypt.genSalt(10);
        const passwordHash = await bcrypt.hash('Coach@123', salt);
        const newUser = await this.prisma.user.create({
          data: {
            name: dto.name || `${dto.specialization} Coach`,
            email: dto.email || `coach.${Date.now()}@playxera.com`,
            mobile: dto.phone || null,
            passwordHash,
            role: Role.COACH,
            isVerified: true,
          },
        });
        userId = newUser.id;
      }
    }

    const existing = await this.prisma.coachProfile.findUnique({
      where: { userId },
    });

    if (existing) {
      return this.prisma.coachProfile.update({
        where: { userId },
        data: {
          specialization: dto.specialization,
          sportId: dto.sportId || undefined,
          experienceYears: dto.experienceYears !== undefined ? Number(dto.experienceYears) : undefined,
          qualification: dto.qualification !== undefined ? dto.qualification : undefined,
          city: dto.city !== undefined ? dto.city : undefined,
          state: dto.state !== undefined ? dto.state : undefined,
          locationAddress: dto.locationAddress !== undefined ? dto.locationAddress : undefined,
          bio: dto.bio !== undefined ? dto.bio : undefined,
          phone: dto.phone !== undefined ? dto.phone : undefined,
          email: dto.email !== undefined ? dto.email : undefined,
          certifications: dto.certifications !== undefined ? dto.certifications : undefined,
          mode: dto.mode ? (dto.mode.toUpperCase() as CoachMode) : undefined,
          onlineEnabled: dto.onlineEnabled !== undefined ? Boolean(dto.onlineEnabled) : undefined,
          offlineEnabled: dto.offlineEnabled !== undefined ? Boolean(dto.offlineEnabled) : undefined,
          hourlyRate: dto.hourlyRate !== undefined ? Number(dto.hourlyRate) : undefined,
          verificationStatus: dto.verificationStatus ? (dto.verificationStatus.toUpperCase() as VerificationStatus) : undefined,
        },
        include: {
          user: { select: { id: true, name: true, email: true, mobile: true } },
          sport: true,
        },
      });
    }

    const mode = (dto.mode?.toUpperCase() as CoachMode) || CoachMode.BOTH;
    const vStatus = dto.verificationStatus ? (dto.verificationStatus.toUpperCase() as VerificationStatus) : VerificationStatus.VERIFIED;

    return this.prisma.coachProfile.create({
      data: {
        userId,
        specialization: dto.specialization,
        sportId: dto.sportId || null,
        experienceYears: dto.experienceYears ? Number(dto.experienceYears) : 0,
        qualification: dto.qualification || null,
        city: dto.city || null,
        state: dto.state || null,
        locationAddress: dto.locationAddress || null,
        bio: dto.bio || null,
        phone: dto.phone || null,
        email: dto.email || null,
        certifications: dto.certifications ? dto.certifications : Prisma.JsonNull,
        mode: mode,
        onlineEnabled: dto.onlineEnabled !== undefined ? Boolean(dto.onlineEnabled) : (mode === CoachMode.ONLINE || mode === CoachMode.BOTH),
        offlineEnabled: dto.offlineEnabled !== undefined ? Boolean(dto.offlineEnabled) : (mode === CoachMode.OFFLINE || mode === CoachMode.BOTH),
        hourlyRate: dto.hourlyRate ? Number(dto.hourlyRate) : 800,
        verificationStatus: vStatus,
        isAvailable: true,
      },
      include: {
        user: { select: { id: true, name: true, email: true, mobile: true } },
        sport: true,
      },
    });
  }

  async updateProfile(userId: string, dto: UpdateCoachDto) {
    const coach = await this.prisma.coachProfile.findUnique({
      where: { userId },
    });

    if (!coach) {
      throw new NotFoundException('Coach profile not found for authenticated user');
    }

    return this.prisma.coachProfile.update({
      where: { id: coach.id },
      data: {
        ...(dto.bio !== undefined ? { bio: dto.bio } : {}),
        ...(dto.experienceYears !== undefined ? { experienceYears: dto.experienceYears } : {}),
        ...(dto.specialization !== undefined ? { specialization: dto.specialization } : {}),
        ...(dto.qualification !== undefined ? { qualification: dto.qualification } : {}),
        ...(dto.city !== undefined ? { city: dto.city } : {}),
        ...(dto.state !== undefined ? { state: dto.state } : {}),
        ...(dto.country !== undefined ? { country: dto.country } : {}),
        ...(dto.phone !== undefined ? { phone: dto.phone } : {}),
        ...(dto.email !== undefined ? { email: dto.email } : {}),
        ...(dto.certifications !== undefined ? { certifications: dto.certifications } : {}),
        ...(dto.achievements !== undefined ? { achievements: dto.achievements } : {}),
        ...(dto.isAvailable !== undefined ? { isAvailable: dto.isAvailable } : {}),
      },
    });
  }

  // Availability & Slots Calculation
  async getAvailability(idOrUserId: string) {
    const coach = await this.findOne(idOrUserId);
    return this.prisma.coachAvailability.findMany({
      where: { coachId: coach.id },
      orderBy: { dayOfWeek: 'asc' },
    });
  }

  async getAvailableSlots(idOrUserId: string, date: string, durationMinutes = 60) {
    const coach = await this.findOne(idOrUserId);

    // Calculate Day of Week from YYYY-MM-DD
    const dateObj = new Date(date);
    const dayNames = ['SUNDAY', 'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY'];
    const dayOfWeek = dayNames[dateObj.getDay()];

    // 1. Fetch coach availability for this day of week
    const availabilityWindows = await this.prisma.coachAvailability.findMany({
      where: {
        coachId: coach.id,
        dayOfWeek: dayOfWeek,
        isAvailable: true,
      },
    });

    // 2. Fetch existing bookings on this date
    const existingBookings = await this.prisma.coachBooking.findMany({
      where: {
        coachId: coach.id,
        date: date,
        status: { in: ['CONFIRMED', 'PENDING'] },
      },
    });

    const bookedSlotsSet = new Set(existingBookings.map((b) => `${b.startTime}-${b.endTime}`));

    // Default windows if coach hasn't configured specific day-of-week slots
    const windows = availabilityWindows.length > 0
      ? availabilityWindows
      : [
          { startTime: '08:00 AM', endTime: '12:00 PM' },
          { startTime: '04:00 PM', endTime: '08:00 PM' },
        ];

    const slots: any[] = [];
    for (const w of windows) {
      // Parse start and end hours
      const parseHour = (str: string) => {
        let clean = str.trim().toUpperCase();
        let isPM = clean.includes('PM');
        clean = clean.replace('AM', '').replace('PM', '').trim();
        const parts = clean.split(':');
        let hour = parseInt(parts[0], 10) || 8;
        if (isPM && hour < 12) hour += 12;
        if (!isPM && hour === 12) hour = 0;
        return hour;
      };

      const startH = parseHour(w.startTime);
      const endH = parseHour(w.endTime);

      for (let h = startH; h < endH; h += Math.ceil(durationMinutes / 60)) {
        const sH = h % 12 === 0 ? 12 : h % 12;
        const eH = (h + 1) % 12 === 0 ? 12 : (h + 1) % 12;
        const sPeriod = h >= 12 ? 'PM' : 'AM';
        const ePeriod = (h + 1) >= 12 ? 'PM' : 'AM';

        const startTimeStr = `${sH.toString().padStart(2, '0')}:00 ${sPeriod}`;
        const endTimeStr = `${eH.toString().padStart(2, '0')}:00 ${ePeriod}`;
        const slotKey = `${startTimeStr}-${endTimeStr}`;

        const isBooked = bookedSlotsSet.has(slotKey) || bookedSlotsSet.has(startTimeStr);

        slots.push({
          id: `slot_${coach.id}_${date}_${h}`,
          coachId: coach.id,
          date: date,
          startTime: startTimeStr,
          endTime: endTimeStr,
          isAvailable: !isBooked,
          status: isBooked ? 'BOOKED' : 'AVAILABLE',
          price: coach.hourlyRate,
        });
      }
    }

    return slots;
  }

  async addAvailability(userId: string, dto: CreateCoachAvailabilityDto) {
    const coach = await this.findOne(userId);

    if (dto.startTime >= dto.endTime) {
      throw new BadRequestException('Availability start time must be strictly before end time');
    }

    const existing = await this.prisma.coachAvailability.findFirst({
      where: {
        coachId: coach.id,
        dayOfWeek: dto.dayOfWeek.toUpperCase(),
        startTime: dto.startTime,
        endTime: dto.endTime,
      },
    });

    if (existing) {
      throw new BadRequestException('Exact availability slot already exists');
    }

    return this.prisma.coachAvailability.create({
      data: {
        coachId: coach.id,
        dayOfWeek: dto.dayOfWeek.toUpperCase(),
        startTime: dto.startTime,
        endTime: dto.endTime,
        isAvailable: dto.isAvailable !== undefined ? dto.isAvailable : true,
      },
    });
  }

  async deleteAvailability(availabilityId: string, userId: string) {
    const coach = await this.findOne(userId);

    const slot = await this.prisma.coachAvailability.findUnique({
      where: { id: availabilityId },
    });

    if (!slot || slot.coachId !== coach.id) {
      throw new NotFoundException('Availability slot not found');
    }

    return this.prisma.coachAvailability.delete({
      where: { id: availabilityId },
    });
  }

  // Pricing Plans
  async getPricingPlans(idOrUserId: string) {
    const coach = await this.findOne(idOrUserId);
    return this.prisma.coachPricingPlan.findMany({
      where: { coachId: coach.id, isActive: true },
    });
  }

  async addPricingPlan(userId: string, dto: CreateCoachPricingDto) {
    const coach = await this.findOne(userId);
    return this.prisma.coachPricingPlan.create({
      data: {
        coachId: coach.id,
        mode: dto.mode,
        sessionType: dto.sessionType || 'ONE_TO_ONE',
        durationMinutes: dto.durationMinutes || 60,
        price: dto.price,
      },
    });
  }

  // Bookings System (REAL MySQL BACKEND)
  async createBooking(playerId: string, dto: CreateCoachBookingDto) {
    const coach = await this.findOne(dto.coachId);

    if (coach.verificationStatus !== 'VERIFIED') {
      throw new BadRequestException('Coach is not verified');
    }

    if (!coach.isAvailable) {
      throw new BadRequestException('Coach is currently not available for bookings');
    }

    // Validate mode
    const selectedMode = (dto.mode as CoachMode) || 'OFFLINE';
    if (coach.mode !== 'BOTH' && coach.mode !== selectedMode) {
      throw new BadRequestException(`${selectedMode} coaching is not available for this coach`);
    }

    // Determine trusted price from pricing plan or coach hourly rate
    let calculatedAmount = coach.hourlyRate;
    if (dto.pricingPlanId) {
      const plan = await this.prisma.coachPricingPlan.findUnique({
        where: { id: dto.pricingPlanId },
      });
      if (plan && plan.isActive) {
        calculatedAmount = plan.price;
      }
    }

    // Double Booking Prevention Check
    return await this.prisma.$transaction(async (tx) => {
      const existingConflict = await tx.coachBooking.findFirst({
        where: {
          coachId: coach.id,
          date: dto.date,
          startTime: dto.startTime,
          status: { in: ['CONFIRMED', 'PENDING'] },
        },
      });

      if (existingConflict) {
        throw new BadRequestException('Selected slot has already been booked');
      }

      const booking = await tx.coachBooking.create({
        data: {
          coachId: coach.id,
          playerId: playerId,
          sportId: dto.sportId || coach.sportId,
          pricingPlanId: dto.pricingPlanId || null,
          mode: selectedMode,
          sessionType: dto.sessionType || 'ONE_TO_ONE',
          date: dto.date,
          startTime: dto.startTime,
          endTime: dto.endTime,
          amount: calculatedAmount,
          currency: 'INR',
          status: 'CONFIRMED',
          locationAddress: dto.locationAddress || coach.locationAddress || coach.city || null,
          meetingLink: selectedMode === 'ONLINE' ? `https://playxera.com/meet/coach_${coach.id}_${Date.now()}` : null,
          notes: dto.notes || null,
        },
        include: {
          coach: {
            include: { user: { select: { id: true, name: true } } },
          },
          sport: true,
          pricingPlan: true,
        },
      });

      return booking;
    });
  }

  async getPlayerBookings(playerId: string) {
    return this.prisma.coachBooking.findMany({
      where: { playerId },
      include: {
        coach: {
          include: {
            user: { select: { id: true, name: true } },
            sport: true,
          },
        },
        sport: true,
        pricingPlan: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async cancelBooking(bookingId: string, userId: string, reason?: string) {
    const booking = await this.prisma.coachBooking.findUnique({
      where: { id: bookingId },
    });

    if (!booking) {
      throw new NotFoundException('Booking not found');
    }

    if (booking.playerId !== userId) {
      const coach = await this.prisma.coachProfile.findUnique({
        where: { userId },
      });
      if (!coach || coach.id !== booking.coachId) {
        throw new ForbiddenException('Not authorized to cancel this booking');
      }
    }

    return this.prisma.coachBooking.update({
      where: { id: bookingId },
      data: {
        status: 'CANCELLED',
        cancelledAt: new Date(),
        cancelReason: reason || 'Cancelled by user',
      },
    });
  }

  // Reviews System
  async getReviews(idOrUserId: string) {
    const coach = await this.findOne(idOrUserId);
    return this.prisma.coachReview.findMany({
      where: { coachId: coach.id },
      include: {
        player: { select: { id: true, name: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async addReview(coachId: string, playerId: string, dto: CreateCoachReviewDto) {
    const coach = await this.findOne(coachId);

    const review = await this.prisma.coachReview.create({
      data: {
        coachId: coach.id,
        playerId: playerId,
        bookingId: dto.bookingId || null,
        rating: dto.rating,
        comment: dto.comment || null,
      },
    });

    // Recalculate average rating & total reviews
    const aggregate = await this.prisma.coachReview.aggregate({
      where: { coachId: coach.id },
      _avg: { rating: true },
      _count: { rating: true },
    });

    await this.prisma.coachProfile.update({
      where: { id: coach.id },
      data: {
        ratingAverage: Math.round((aggregate._avg.rating || 0) * 10) / 10,
        totalReviews: aggregate._count.rating || 0,
      },
    });

    return review;
  }

  async updateVerificationStatus(id: string, status: 'APPROVED' | 'VERIFIED' | 'REJECTED') {
    const coach = await this.findOne(id);
    const targetStatus = status === 'APPROVED' ? 'VERIFIED' : status;

    return this.prisma.coachProfile.update({
      where: { id: coach.id },
      data: { verificationStatus: targetStatus as any },
    });
  }

  async getAllCoachBookings(page: number = 1, limit: number = 20) {
    const pageNum = Math.max(1, page);
    const limitNum = Math.min(100, Math.max(1, limit));
    const skip = (pageNum - 1) * limitNum;

    const [data, total] = await Promise.all([
      this.prisma.coachBooking.findMany({
        skip,
        take: limitNum,
        include: {
          coach: {
            include: { user: { select: { id: true, name: true, email: true, mobile: true } } },
          },
          player: {
            select: { id: true, name: true, email: true, mobile: true },
          },
          sport: true,
          pricingPlan: true,
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.coachBooking.count(),
    ]);

    return {
      data,
      meta: { page: pageNum, limit: limitNum, total, totalPages: Math.ceil(total / limitNum) || 1 },
    };
  }
}
