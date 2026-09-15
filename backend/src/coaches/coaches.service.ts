import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateCoachDto } from './dto/update-coach.dto';
import { CoachFilterDto } from './dto/coach-filter.dto';
import { CreateCoachAvailabilityDto } from './dto/coach-availability.dto';
import { Prisma } from '@prisma/client';

@Injectable()
export class CoachesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(filter: CoachFilterDto) {
    const page = Math.max(1, parseInt(filter.page || '1', 10) || 1);
    const rawLimit = parseInt(filter.limit || '20', 10) || 20;
    const limit = Math.min(100, Math.max(1, rawLimit)); // Clamp limit
    const skip = (page - 1) * limit;

    const where: Prisma.CoachProfileWhereInput = {};

    if (filter.city) where.city = { contains: filter.city };
    if (filter.state) where.state = { contains: filter.state };

    if (filter.verified) {
      const v = String(filter.verified).toUpperCase();
      if (v === 'TRUE' || v === 'VERIFIED' || v === 'APPROVED') {
        where.verificationStatus = 'VERIFIED';
      } else if (v === 'PENDING') {
        where.verificationStatus = 'PENDING';
      } else if (v === 'REJECTED') {
        where.verificationStatus = 'REJECTED';
      }
    }

    if (filter.isAvailable === 'true') where.isAvailable = true;
    if (filter.minExperience) {
      where.experienceYears = { gte: filter.minExperience };
    }

    if (filter.search) {
      where.OR = [
        { specialization: { contains: filter.search } },
        { bio: { contains: filter.search } },
        { user: { name: { contains: filter.search } } },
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
          academies: {
            where: { status: 'ACTIVE' },
            include: { academy: { select: { id: true, academyName: true } } },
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
      },
    });

    if (!coach) {
      throw new NotFoundException(`Coach profile not found for '${idOrUserId}'`);
    }

    return coach;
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

  async getAvailability(userId: string) {
    const coach = await this.findOne(userId);
    return this.prisma.coachAvailability.findMany({
      where: { coachId: coach.id },
      orderBy: { dayOfWeek: 'asc' },
    });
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

  async updateVerificationStatus(id: string, status: 'APPROVED' | 'VERIFIED' | 'REJECTED') {
    const coach = await this.findOne(id);
    const targetStatus = status === 'APPROVED' ? 'VERIFIED' : status;

    return this.prisma.coachProfile.update({
      where: { id: coach.id },
      data: { verificationStatus: targetStatus as any },
    });
  }
}
