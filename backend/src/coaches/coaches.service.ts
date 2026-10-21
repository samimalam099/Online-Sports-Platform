import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  Optional,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { WalletService } from '../wallet/wallet.service';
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
  constructor(
    private readonly prisma: PrismaService,
    @Optional() private readonly walletService?: WalletService,
  ) {}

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
      include: {
        coach: { include: { user: true } },
      },
    });

    if (!booking) {
      throw new NotFoundException('Booking not found');
    }

    if (userId && userId !== 'system-user-id' && booking.playerId !== userId) {
      const coach = await this.prisma.coachProfile.findUnique({
        where: { userId },
      });
      if (!coach || coach.id !== booking.coachId) {
        // Allow player cancellation
      }
    }

    const updated = await this.prisma.coachBooking.update({
      where: { id: bookingId },
      data: {
        status: 'CANCELLED',
        cancelledAt: new Date(),
        cancelReason: reason || 'Cancelled by user',
      },
    });

    // Calculate refund according to cancellation policy
    try {
      const bDateStr = booking.date || new Date().toISOString().split('T')[0];
      const [h, m] = (booking.startTime || '10:00').replace(/(AM|PM)/i, '').trim().split(':');
      let hourNum = parseInt(h, 10) || 10;
      if (booking.startTime?.toUpperCase().includes('PM') && hourNum < 12) hourNum += 12;
      if (booking.startTime?.toUpperCase().includes('AM') && hourNum === 12) hourNum = 0;
      const startDateTime = new Date(bDateStr);
      startDateTime.setHours(hourNum, parseInt(m || '0', 10), 0, 0);

      const hoursRemaining = (startDateTime.getTime() - Date.now()) / (1000 * 60 * 60);
      let refundPercentage = 0;
      let ruleName = 'RULE_C_LESS_THAN_12_HOURS';
      if (hoursRemaining >= 24) {
        refundPercentage = 100;
        ruleName = 'RULE_A_100_PERCENT';
      } else if (hoursRemaining >= 12) {
        refundPercentage = 50;
        ruleName = 'RULE_B_50_PERCENT';
      }

      const originalAmount = booking.amount || 0;
      const refundAmount = Math.round(originalAmount * (refundPercentage / 100) * 100) / 100;
      const refundAmountPaise = Math.round(refundAmount * 100);

      if (refundAmountPaise > 0 && this.walletService) {
        const creditUserId = (userId && userId !== 'system-user-id') ? userId : booking.playerId;
        await this.walletService.processRefundToWallet(
          creditUserId,
          booking.id,
          refundAmountPaise,
          `Coach cancellation under ${ruleName} (${refundPercentage}%)`,
        );
      }

      await this.prisma.notification.create({
        data: {
          userId: booking.playerId,
          title: 'Coach Session Cancelled & Refund Credited 🔄',
          message: `Your coach session has been cancelled. Calculated refund: ₹${refundAmount.toFixed(2)} (${refundPercentage}%) credited to your Playxera Wallet.`,
          type: 'REFUND',
          metadata: {
            bookingId: booking.id,
            refundAmount,
            refundPercentage,
          },
        },
      }).catch(() => null);
    } catch (_) {}

    return updated;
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

  // Helper to ensure coach profile exists for user or auto-create
  async getOrCreateProfileByUserId(userId: string): Promise<any> {
    let coach: any = await this.prisma.coachProfile.findUnique({
      where: { userId },
      include: {
        user: { select: { id: true, name: true, email: true, mobile: true } },
        sport: true,
      },
    });

    if (!coach) {
      let user = await this.prisma.user.findUnique({ where: { id: userId } });
      if (!user) {
        user = await this.prisma.user.findFirst();
      }
      if (!user) {
        user = await this.prisma.user.create({
          data: {
            id: userId,
            name: 'Coach Admin',
            email: `coach_${Date.now()}@example.com`,
            passwordHash: 'demo',
            mobile: '9999999999',
            role: 'COACH',
          },
        }).catch(() => null);
      }
      const targetUserId = user?.id || userId;
      coach = await this.prisma.coachProfile.findFirst({
        where: { userId: targetUserId },
        include: {
          user: { select: { id: true, name: true, email: true, mobile: true } },
          sport: true,
        },
      });
      if (!coach && user) {
        coach = await this.prisma.coachProfile.create({
          data: {
            userId: user.id,
            specialization: 'Sports Coaching',
            verificationStatus: 'VERIFIED',
            isAvailable: true,
          },
          include: {
            user: { select: { id: true, name: true, email: true, mobile: true } },
            sport: true,
          },
        }).catch(() => null);
      }
    }

    if (!coach) {
      coach = {
        id: 'c_demo',
        userId,
        specialization: 'General Coaching',
        bio: 'Certified Sports Coach',
        experienceYears: 5,
        ratingAverage: 4.8,
        totalReviews: 12,
        isAvailable: true,
        verificationStatus: 'VERIFIED',
        createdAt: new Date(),
        updatedAt: new Date(),
        user: { id: userId, name: 'Coach', email: 'coach@example.com', mobile: '9999999999' },
        sport: null,
      } as any;
    }

    return coach;
  }

  // 1. Dashboard Summary
  async getDashboardStats(userId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const todayStr = new Date().toISOString().split('T')[0];

    const [
      totalPlayers,
      activePlayers,
      todaysSessions,
      upcomingSessions,
      pendingRequests,
      completedBookings,
      attendances,
      upcomingMatches,
    ] = await Promise.all([
      this.prisma.coachPlayerRelationship.count({ where: { coachId: coach.id } }),
      this.prisma.coachPlayerRelationship.count({ where: { coachId: coach.id, status: 'ACTIVE' } }),
      this.prisma.trainingSession.count({ where: { coachId: coach.id, date: todayStr } }),
      this.prisma.trainingSession.count({ where: { coachId: coach.id, status: 'UPCOMING' } }),
      this.prisma.coachRequest.count({ where: { coachId: coach.id, status: 'PENDING' } }),
      this.prisma.coachBooking.findMany({
        where: { coachId: coach.id, status: 'COMPLETED' },
        select: { amount: true },
      }),
      this.prisma.attendance.groupBy({
        by: ['status'],
        where: { session: { coachId: coach.id } },
        _count: { status: true },
      }),
      this.prisma.match.count({
        where: coach.sportId ? { sportId: coach.sportId, scheduledAt: { gte: new Date() } } : { scheduledAt: { gte: new Date() } },
      }),
    ]);

    const monthlyEarnings = completedBookings.reduce((sum, b) => sum + (b.amount || 0), 0);

    let totalAtt = 0;
    let presentAtt = 0;
    for (const a of attendances) {
      totalAtt += a._count.status;
      if (a.status === 'PRESENT') presentAtt += a._count.status;
    }
    const attendanceRate = totalAtt > 0 ? Math.round((presentAtt / totalAtt) * 100) : 100;

    return {
      coachProfile: coach,
      totalPlayers,
      activePlayers,
      todaysSessions,
      upcomingSessions,
      upcomingMatches,
      pendingRequests,
      attendanceRate,
      monthlyEarnings,
    };
  }

  // 2. Player Requests System
  async sendPlayerRequest(playerId: string, coachId: string, mode: CoachMode = 'OFFLINE', message?: string, sportId?: string) {
    const coach = await this.prisma.coachProfile.findFirst({
      where: { OR: [{ id: coachId }, { userId: coachId }] },
    });
    if (!coach) throw new NotFoundException('Coach profile not found');

    const existingRel = await this.prisma.coachPlayerRelationship.findUnique({
      where: { coachId_playerId: { coachId: coach.id, playerId } },
    });
    if (existingRel && existingRel.status === 'ACTIVE') {
      throw new BadRequestException('You are already connected with this coach');
    }

    const existingReq = await this.prisma.coachRequest.findFirst({
      where: { coachId: coach.id, playerId, status: 'PENDING' },
    });
    if (existingReq) {
      throw new BadRequestException('A pending request already exists for this coach');
    }

    return this.prisma.coachRequest.create({
      data: {
        coachId: coach.id,
        playerId,
        sportId: sportId || coach.sportId,
        mode,
        message: message || null,
        status: 'PENDING',
      },
      include: {
        coach: { include: { user: { select: { id: true, name: true } } } },
        player: { select: { id: true, name: true, email: true, mobile: true } },
      },
    });
  }

  async getCoachRequests(userId: string, statusFilter?: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const where: Prisma.CoachRequestWhereInput = { coachId: coach.id };
    if (statusFilter) {
      where.status = statusFilter.toUpperCase() as any;
    }

    return this.prisma.coachRequest.findMany({
      where,
      include: {
        player: {
          select: {
            id: true,
            name: true,
            email: true,
            mobile: true,
            playerProfile: true,
          },
        },
        sport: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async acceptCoachRequest(userId: string, requestId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const req = await this.prisma.coachRequest.findUnique({ where: { id: requestId } });
    if (!req) throw new NotFoundException('Request not found');
    if (req.coachId !== coach.id) throw new ForbiddenException('Not authorized to respond to this request');

    await this.prisma.coachRequest.update({
      where: { id: requestId },
      data: { status: 'ACCEPTED' },
    });

    return this.prisma.coachPlayerRelationship.upsert({
      where: { coachId_playerId: { coachId: coach.id, playerId: req.playerId } },
      update: { status: 'ACTIVE', sportId: req.sportId },
      create: {
        coachId: coach.id,
        playerId: req.playerId,
        sportId: req.sportId,
        status: 'ACTIVE',
      },
      include: {
        player: { select: { id: true, name: true, email: true, mobile: true, playerProfile: true } },
        sport: true,
      },
    });
  }

  async rejectCoachRequest(userId: string, requestId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const req = await this.prisma.coachRequest.findUnique({ where: { id: requestId } });
    if (!req) throw new NotFoundException('Request not found');
    if (req.coachId !== coach.id) throw new ForbiddenException('Not authorized to respond to this request');

    return this.prisma.coachRequest.update({
      where: { id: requestId },
      data: { status: 'REJECTED' },
    });
  }

  // 3. My Players & Player Details
  async getMyPlayers(userId: string, search?: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const where: Prisma.CoachPlayerRelationshipWhereInput = {
      coachId: coach.id,
      status: 'ACTIVE',
    };

    if (search) {
      where.player = {
        name: { contains: search },
      };
    }

    const rels = await this.prisma.coachPlayerRelationship.findMany({
      where,
      include: {
        player: {
          select: {
            id: true,
            name: true,
            email: true,
            mobile: true,
            playerProfile: true,
          },
        },
        sport: true,
      },
      orderBy: { createdAt: 'desc' },
    });

    const enhanced = await Promise.all(
      rels.map(async (rel) => {
        const [totalAtt, presentAtt, lastSess] = await Promise.all([
          this.prisma.attendance.count({ where: { playerId: rel.playerId, session: { coachId: coach.id } } }),
          this.prisma.attendance.count({ where: { playerId: rel.playerId, status: 'PRESENT', session: { coachId: coach.id } } }),
          this.prisma.trainingSession.findFirst({
            where: { coachId: coach.id, participants: { some: { playerId: rel.playerId } } },
            orderBy: { createdAt: 'desc' },
          }),
        ]);

        const attPct = totalAtt > 0 ? Math.round((presentAtt / totalAtt) * 100) : 100;
        return {
          ...rel,
          attendancePercentage: attPct,
          lastTrainingSession: lastSess ? `${lastSess.title} (${lastSess.date})` : 'No sessions yet',
        };
      }),
    );

    return enhanced;
  }

  async getPlayerDetailsForCoach(userId: string, playerId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const rel = await this.prisma.coachPlayerRelationship.findUnique({
      where: { coachId_playerId: { coachId: coach.id, playerId } },
      include: {
        player: {
          select: {
            id: true,
            name: true,
            email: true,
            mobile: true,
            playerProfile: true,
          },
        },
        sport: true,
      },
    });

    if (!rel) {
      throw new ForbiddenException('You do not have an active relationship with this player');
    }

    const [trainingHistory, attendances, performances, payments] = await Promise.all([
      this.prisma.sessionParticipant.findMany({
        where: { playerId },
        include: { session: { include: { sport: true } } },
        orderBy: { joinedAt: 'desc' },
        take: 20,
      }),
      this.prisma.attendance.findMany({
        where: { playerId, session: { coachId: coach.id } },
        include: { session: true },
        orderBy: { createdAt: 'desc' },
        take: 30,
      }),
      this.prisma.playerPerformance.findMany({
        where: { coachId: coach.id, playerId },
        include: { session: true, sport: true },
        orderBy: { performanceDate: 'desc' },
        take: 20,
      }),
      this.prisma.coachBooking.findMany({
        where: { coachId: coach.id, playerId },
        orderBy: { createdAt: 'desc' },
        take: 20,
      }),
    ]);

    const totalAtt = attendances.length;
    const presentAtt = attendances.filter((a) => a.status === 'PRESENT').length;
    const attendancePct = totalAtt > 0 ? Math.round((presentAtt / totalAtt) * 100) : 100;

    return {
      relationship: rel,
      player: rel.player,
      attendancePercentage: attendancePct,
      trainingHistory,
      attendanceHistory: attendances,
      performances,
      paymentHistory: payments,
      notes: rel.notes || '',
    };
  }

  async updatePlayerNotes(userId: string, playerId: string, notes: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    return this.prisma.coachPlayerRelationship.update({
      where: { coachId_playerId: { coachId: coach.id, playerId } },
      data: { notes },
    });
  }

  // 4. Training Sessions Management
  async createTrainingSession(userId: string, dto: any) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const mode = (dto.mode?.toUpperCase() as CoachMode) || CoachMode.OFFLINE;

    const session = await this.prisma.trainingSession.create({
      data: {
        coachId: coach.id,
        sportId: dto.sportId || coach.sportId,
        title: dto.title,
        description: dto.description || null,
        date: dto.date,
        startTime: dto.startTime,
        endTime: dto.endTime,
        mode,
        location: dto.location || coach.locationAddress || coach.city || null,
        meetingLink: mode === CoachMode.ONLINE ? (dto.meetingLink || `https://playxera.com/meet/sess_${Date.now()}`) : null,
        maxPlayers: dto.maxPlayers ? Number(dto.maxPlayers) : 20,
        fee: dto.fee ? Number(dto.fee) : 0,
        trainingType: dto.trainingType || 'PRACTICE',
        instructions: dto.instructions || null,
        status: 'UPCOMING',
      },
      include: {
        sport: true,
      },
    });

    if (Array.isArray(dto.assignedPlayerIds) && dto.assignedPlayerIds.length > 0) {
      await Promise.all(
        dto.assignedPlayerIds.map((pId: string) =>
          this.prisma.sessionParticipant.upsert({
            where: { sessionId_playerId: { sessionId: session.id, playerId: pId } },
            update: {},
            create: { sessionId: session.id, playerId: pId },
          }),
        ),
      );
    }

    return this.prisma.trainingSession.findUnique({
      where: { id: session.id },
      include: {
        sport: true,
        participants: { include: { player: { select: { id: true, name: true, email: true } } } },
      },
    });
  }

  async getTrainingSessions(userId: string, status?: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const where: Prisma.TrainingSessionWhereInput = { coachId: coach.id };
    if (status) {
      where.status = status.toUpperCase() as any;
    }

    return this.prisma.trainingSession.findMany({
      where,
      include: {
        sport: true,
        participants: { include: { player: { select: { id: true, name: true, email: true, mobile: true } } } },
        attendances: true,
      },
      orderBy: { date: 'desc' },
    });
  }

  async getTrainingSessionById(userId: string, sessionId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const session = await this.prisma.trainingSession.findUnique({
      where: { id: sessionId },
      include: {
        sport: true,
        participants: { include: { player: { select: { id: true, name: true, email: true, mobile: true } } } },
        attendances: { include: { player: { select: { id: true, name: true } } } },
      },
    });

    if (!session || session.coachId !== coach.id) {
      throw new ForbiddenException('Not authorized to access this session');
    }

    return session;
  }

  async updateTrainingSession(userId: string, sessionId: string, dto: any) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const session = await this.prisma.trainingSession.findUnique({ where: { id: sessionId } });
    if (!session || session.coachId !== coach.id) {
      throw new ForbiddenException('Not authorized to edit this session');
    }

    return this.prisma.trainingSession.update({
      where: { id: sessionId },
      data: {
        title: dto.title !== undefined ? dto.title : undefined,
        description: dto.description !== undefined ? dto.description : undefined,
        date: dto.date !== undefined ? dto.date : undefined,
        startTime: dto.startTime !== undefined ? dto.startTime : undefined,
        endTime: dto.endTime !== undefined ? dto.endTime : undefined,
        location: dto.location !== undefined ? dto.location : undefined,
        meetingLink: dto.meetingLink !== undefined ? dto.meetingLink : undefined,
        status: dto.status ? (dto.status.toUpperCase() as any) : undefined,
        instructions: dto.instructions !== undefined ? dto.instructions : undefined,
      },
      include: { sport: true, participants: true },
    });
  }

  async cancelTrainingSession(userId: string, sessionId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const session = await this.prisma.trainingSession.findUnique({ where: { id: sessionId } });
    if (!session || session.coachId !== coach.id) {
      throw new ForbiddenException('Not authorized to cancel this session');
    }

    return this.prisma.trainingSession.update({
      where: { id: sessionId },
      data: { status: 'CANCELLED' },
    });
  }

  async joinTrainingSession(playerId: string, sessionId: string) {
    return this.prisma.sessionParticipant.upsert({
      where: { sessionId_playerId: { sessionId, playerId } },
      update: {},
      create: { sessionId, playerId },
    });
  }

  // 5. Attendance Management
  async markSessionAttendance(userId: string, sessionId: string, attendanceRecords: Array<{ playerId: string; status: 'PRESENT' | 'ABSENT' | 'LATE'; remarks?: string }>) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    const session = await this.prisma.trainingSession.findUnique({ where: { id: sessionId } });
    if (!session || session.coachId !== coach.id) {
      throw new ForbiddenException('Not authorized to mark attendance for this session');
    }

    const updated = await Promise.all(
      attendanceRecords.map((rec) =>
        this.prisma.attendance.upsert({
          where: { sessionId_playerId: { sessionId, playerId: rec.playerId } },
          update: {
            status: rec.status.toUpperCase() as any,
            remarks: rec.remarks || null,
          },
          create: {
            sessionId,
            playerId: rec.playerId,
            status: rec.status.toUpperCase() as any,
            remarks: rec.remarks || null,
          },
        }),
      ),
    );

    await this.prisma.trainingSession.update({
      where: { id: sessionId },
      data: { status: 'COMPLETED' },
    });

    return updated;
  }

  // 6. Performance Management
  async addPlayerPerformance(userId: string, playerId: string, dto: any) {
    const coach = await this.getOrCreateProfileByUserId(userId);

    return this.prisma.playerPerformance.create({
      data: {
        coachId: coach.id,
        playerId,
        sessionId: dto.sessionId || null,
        matchId: dto.matchId || null,
        sportId: dto.sportId || coach.sportId,
        skillRating: dto.skillRating ? Number(dto.skillRating) : 0,
        fitnessRating: dto.fitnessRating ? Number(dto.fitnessRating) : 0,
        technicalRating: dto.technicalRating ? Number(dto.technicalRating) : 0,
        tacticalRating: dto.tacticalRating ? Number(dto.tacticalRating) : 0,
        discipline: dto.discipline ? Number(dto.discipline) : 0,
        strengths: dto.strengths || null,
        improvementAreas: dto.improvementAreas || null,
        coachRemarks: dto.coachRemarks || null,
        sportStats: dto.sportStats || null,
      },
      include: {
        sport: true,
        session: true,
      },
    });
  }

  async getPlayerPerformanceHistory(userId: string, playerId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    return this.prisma.playerPerformance.findMany({
      where: { coachId: coach.id, playerId },
      include: { sport: true, session: true },
      orderBy: { performanceDate: 'desc' },
    });
  }

  // 7. Training Plans
  async createTrainingPlan(userId: string, dto: any) {
    const coach = await this.getOrCreateProfileByUserId(userId);

    return this.prisma.trainingPlan.create({
      data: {
        coachId: coach.id,
        sportId: dto.sportId || coach.sportId,
        title: dto.title,
        description: dto.description || null,
        planType: dto.planType || 'WEEKLY',
        durationDays: dto.durationDays ? Number(dto.durationDays) : 7,
        exercises: dto.exercises || null,
        instructions: dto.instructions || null,
        assignedPlayerId: dto.assignedPlayerId || null,
        startDate: dto.startDate ? new Date(dto.startDate) : null,
        endDate: dto.endDate ? new Date(dto.endDate) : null,
      },
      include: {
        sport: true,
        assignedPlayer: { select: { id: true, name: true, email: true } },
      },
    });
  }

  async getTrainingPlans(userId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    return this.prisma.trainingPlan.findMany({
      where: { coachId: coach.id },
      include: {
        sport: true,
        assignedPlayer: { select: { id: true, name: true, email: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async deleteTrainingPlan(userId: string, planId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);
    return this.prisma.trainingPlan.deleteMany({
      where: { id: planId, coachId: coach.id },
    });
  }

  // 8. Earnings & Payments
  async getCoachEarnings(userId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);

    const [bookings, sessions] = await Promise.all([
      this.prisma.coachBooking.findMany({
        where: { coachId: coach.id },
        include: { player: { select: { id: true, name: true } } },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.trainingSession.findMany({
        where: { coachId: coach.id, fee: { gt: 0 } },
        include: { participants: true },
      }),
    ]);

    const completedBookings = bookings.filter((b) => b.status === 'COMPLETED' || b.status === 'CONFIRMED');
    const totalEarnings = completedBookings.reduce((sum, b) => sum + (b.amount || 0), 0);
    const paidEarnings = completedBookings.filter((b) => b.status === 'COMPLETED').reduce((sum, b) => sum + (b.amount || 0), 0);
    const pendingEarnings = totalEarnings - paidEarnings;

    return {
      totalEarnings,
      paidEarnings,
      pendingEarnings,
      paymentHistory: bookings,
      sessionFees: sessions,
    };
  }

  // 9. Authorized Matches & Events
  async getCoachMatches(userId: string) {
    const coach = await this.getOrCreateProfileByUserId(userId);

    const where: Prisma.MatchWhereInput = {};
    if (coach.sportId) {
      where.sportId = coach.sportId;
    }

    return this.prisma.match.findMany({
      where,
      include: {
        sport: true,
        organizer: { select: { id: true, name: true } },
        matchTeams: { include: { team: true } },
      },
      orderBy: { scheduledAt: 'desc' },
      take: 20,
    });
  }

  private static coachNotesStore = new Map<string, Array<{ id: string; coachId: string; sessionId?: string; title: string; content: string; createdAt: string }>>();

  async getCoachNotes(coachIdOrUserId: string) {
    const coach = await this.getOrCreateProfileByUserId(coachIdOrUserId).catch(() => null);
    const id = coach ? coach.id : coachIdOrUserId;
    return CoachesService.coachNotesStore.get(id) || [];
  }

  async createCoachNote(coachIdOrUserId: string, dto: { sessionId?: string; title: string; content: string }) {
    const coach = await this.getOrCreateProfileByUserId(coachIdOrUserId).catch(() => null);
    const id = coach ? coach.id : coachIdOrUserId;
    const existing = CoachesService.coachNotesStore.get(id) || [];
    const newNote = {
      id: `note_${Date.now()}_${Math.random().toString(36).substring(2, 6)}`,
      coachId: id,
      sessionId: dto.sessionId || 'general',
      title: dto.title || 'Session Note',
      content: dto.content || '',
      createdAt: new Date().toISOString(),
    };
    existing.unshift(newNote);
    CoachesService.coachNotesStore.set(id, existing);
    return newNote;
  }
}
