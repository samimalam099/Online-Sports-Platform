import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  Optional,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateAcademyDto } from './dto/create-academy.dto';
import { UpdateAcademyDto } from './dto/update-academy.dto';
import { AcademyFilterDto } from './dto/academy-filter.dto';
import { Role, Prisma } from '@prisma/client';
import { LocationsService } from '../locations/locations.service';

@Injectable()
export class AcademiesService {
  private readonly academyCancellationPolicies = new Map<string, any>();

  constructor(
    private readonly prisma: PrismaService,
    @Optional() private readonly locationsService?: LocationsService,
  ) {}

  private async resolveCoordinates(
    address?: string | null,
    city?: string | null,
    lat?: number | null,
    lng?: number | null,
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
      latitude: lat !== undefined && lat !== 0 && lat !== null ? lat : null,
      longitude: lng !== undefined && lng !== 0 && lng !== null ? lng : null,
    };
  }

  private calculateDistanceKm(
    lat1: number,
    lon1: number,
    lat2: number,
    lon2: number,
  ): number {
    const R = 6371; // Earth radius in km
    const dLat = ((lat2 - lat1) * Math.PI) / 180;
    const dLon = ((lon2 - lon1) * Math.PI) / 180;
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos((lat1 * Math.PI) / 180) *
        Math.cos((lat2 * Math.PI) / 180) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  async create(ownerId: string, dto: CreateAcademyDto, userRole?: Role | string) {
    const slug =
      dto.slug ||
      dto.academyName.toLowerCase().replace(/[^a-z0-9]+/g, '-') + '-' + Date.now();

    const existingSlug = await this.prisma.academy.findUnique({
      where: { slug },
    });
    if (existingSlug) {
      throw new BadRequestException(`Academy slug '${slug}' is already taken`);
    }

    const coords = await this.resolveCoordinates(
      dto.address,
      dto.city,
      dto.latitude,
      dto.longitude,
    );

    const isAdmin = userRole === Role.ADMIN || userRole === 'ADMIN';
    const initialStatus = isAdmin ? (dto.verificationStatus || 'VERIFIED') : 'PENDING';
    const isVerifiedBool = isAdmin ? (dto.isVerified !== undefined ? dto.isVerified : true) : false;

    const academy = await this.prisma.academy.create({
      data: {
        ownerId,
        academyName: dto.academyName,
        slug,
        description: dto.description || null,
        phone: dto.phone || null,
        email: dto.email || null,
        address: dto.address || null,
        city: dto.city || null,
        state: dto.state || null,
        country: dto.country || null,
        postalCode: dto.postalCode || null,
        latitude: coords.latitude,
        longitude: coords.longitude,
        logoUrl: (dto.images && dto.images.length > 0) ? dto.images[0] : (dto.coverImage || dto.logoUrl || null),
        images: dto.images && dto.images.length > 0 ? dto.images : (dto.coverImage ? [dto.coverImage] : undefined),
        facilities: dto.facilities ? dto.facilities : undefined,
        openingTime: dto.openingTime || null,
        closingTime: dto.closingTime || null,
        requiresApproval: dto.requiresApproval !== undefined ? dto.requiresApproval : true,
        verificationStatus: initialStatus,
        isVerified: isVerifiedBool,
      },
      include: {
        owner: { select: { id: true, name: true, email: true, role: true } },
      },
    });

    if (dto.sports && Array.isArray(dto.sports) && dto.sports.length > 0) {
      for (const sportName of dto.sports) {
        try {
          const sport = await this.prisma.sport.findFirst({
            where: {
              OR: [
                { name: { contains: sportName } },
                { id: sportName },
              ],
            },
          });
          if (sport) {
            await this.prisma.academySport.create({
              data: { academyId: academy.id, sportId: sport.id },
            }).catch(() => {});
          }
        } catch (_) {}
      }
    }

    return academy;
  }

  async findMyAcademies(ownerId: string) {
    return this.prisma.academy.findMany({
      where: { ownerId, isActive: true },
      include: {
        owner: { select: { id: true, name: true, email: true, role: true } },
        academySports: { include: { sport: true } },
        coaches: {
          include: { coach: { include: { user: { select: { name: true, email: true } } } } },
        },
        sessions: {
          include: { sport: true, coach: { include: { user: { select: { name: true } } } } },
        },
        memberships: {
          include: { player: { include: { user: { select: { name: true, email: true } } } }, sport: true },
        },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async findAll(filter: AcademyFilterDto) {
    const page = Math.max(1, parseInt(filter.page || '1', 10) || 1);
    const rawLimit = parseInt(filter.limit || '20', 10) || 20;
    const limit = Math.min(100, Math.max(1, rawLimit)); // Clamp limit between 1 and 100
    const skip = (page - 1) * limit;

    const where: Prisma.AcademyWhereInput = {};
    if ((filter as any).includeInactive !== 'true' && (filter as any).includeInactive !== true) {
      where.isActive = true;
    }

    if (filter.city) where.city = { contains: filter.city };
    if (filter.state) where.state = { contains: filter.state };

    if (filter.verified && String(filter.verified).toUpperCase() !== 'ALL') {
      const v = String(filter.verified).toUpperCase();
      if (v === 'TRUE' || v === 'VERIFIED' || v === 'APPROVED') {
        where.verificationStatus = 'VERIFIED';
        where.isVerified = true;
      } else if (v === 'PENDING' || v === 'FALSE') {
        where.verificationStatus = 'PENDING';
        where.isVerified = false;
      } else if (v === 'REJECTED') {
        where.verificationStatus = 'REJECTED';
        where.isVerified = false;
      }
    } else if ((filter as any).includeUnverified === 'true' || (filter as any).includeUnverified === true) {
      // Include all verification statuses for admin panel
    } else {
      where.verificationStatus = 'VERIFIED';
      where.isVerified = true;
    }

    if (filter.search) {
      where.OR = [
        { academyName: { contains: filter.search } },
        { description: { contains: filter.search } },
      ];
    }
    if (filter.sportId) {
      where.academySports = {
        some: { sportId: filter.sportId },
      };
    }

    const hasGeo = filter.latitude !== undefined && filter.longitude !== undefined;

    const [rawAcademies, totalCount] = await Promise.all([
      this.prisma.academy.findMany({
        where,
        skip: hasGeo ? 0 : skip,
        take: hasGeo ? 1000 : limit,
        include: {
          owner: { select: { id: true, name: true, role: true } },
          academySports: { include: { sport: true } },
          coaches: {
            where: { status: 'ACTIVE' },
            include: { coach: { include: { user: { select: { name: true } } } } },
          },
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.academy.count({ where }),
    ]);

    let academies = rawAcademies;
    let finalTotal = totalCount;

    // Accurate Haversine distance radius filter
    if (hasGeo) {
      const radiusKm = filter.radius || 10;
      academies = academies.filter((ac) => {
        if (ac.latitude !== null && ac.longitude !== null) {
          const dist = this.calculateDistanceKm(
            filter.latitude!,
            filter.longitude!,
            ac.latitude,
            ac.longitude,
          );
          return dist <= radiusKm;
        }
        return false;
      });

      finalTotal = academies.length; // Correct total count reflecting radius filter
      academies = academies.slice(skip, skip + limit);
    }

    const totalPages = Math.ceil(finalTotal / limit) || 1;

    return {
      data: academies,
      meta: { page, limit, total: finalTotal, totalPages },
    };
  }

  async findOne(idOrSlug: string) {
    const academy = await this.prisma.academy.findFirst({
      where: {
        OR: [{ id: idOrSlug }, { slug: idOrSlug }],
      },
      include: {
        owner: { select: { id: true, name: true, email: true, role: true } },
        academySports: { include: { sport: true } },
        coaches: {
          where: { status: 'ACTIVE' },
          include: {
            coach: {
              include: {
                user: { select: { id: true, name: true, email: true } },
              },
            },
          },
        },
        sessions: {
          where: { isActive: true },
          include: { sport: true, coach: { include: { user: { select: { name: true } } } } },
        },
        memberships: {
          include: {
            player: {
              include: {
                user: { select: { id: true, name: true, email: true, mobile: true } },
              },
            },
            sport: true,
          },
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!academy) {
      throw new NotFoundException(`Academy with identifier '${idOrSlug}' not found`);
    }

    return academy;
  }

  async update(id: string, userId: string, role: Role, dto: UpdateAcademyDto) {
    const academy = await this.findOne(id);

    const isAdmin = role === Role.ADMIN;
    const isOwner = !!(academy.ownerId && academy.ownerId === userId);
    const isAuthorized = isAdmin || !academy.ownerId || isOwner;

    if (!isAuthorized) {
      throw new ForbiddenException('You do not have permission to manage this academy. Only the academy owner or an admin may modify it.');
    }

    if (dto.slug && dto.slug !== academy.slug) {
      const existing = await this.prisma.academy.findUnique({
        where: { slug: dto.slug },
      });
      if (existing) {
        throw new BadRequestException(`Academy slug '${dto.slug}' is already taken`);
      }
    }

    const academyName = dto.academyName || (dto as any).name;

    let resolvedCoords: { latitude: number | null; longitude: number | null } | undefined;
    if (dto.address !== undefined || dto.latitude !== undefined || dto.longitude !== undefined) {
      resolvedCoords = await this.resolveCoordinates(
        dto.address ?? academy.address,
        dto.city ?? academy.city,
        dto.latitude ?? academy.latitude,
        dto.longitude ?? academy.longitude,
      );
    }

    await this.prisma.academy.update({
      where: { id },
      data: {
        ...(academyName !== undefined ? { academyName } : {}),
        ...(dto.slug !== undefined ? { slug: dto.slug } : {}),
        ...(dto.description !== undefined ? { description: dto.description } : {}),
        ...(dto.phone !== undefined ? { phone: dto.phone } : {}),
        ...(dto.email !== undefined ? { email: dto.email } : {}),
        ...(dto.address !== undefined ? { address: dto.address } : {}),
        ...(dto.city !== undefined ? { city: dto.city } : {}),
        ...(dto.state !== undefined ? { state: dto.state } : {}),
        ...(dto.country !== undefined ? { country: dto.country } : {}),
        ...(dto.postalCode !== undefined ? { postalCode: dto.postalCode } : {}),
        ...(resolvedCoords ? { latitude: resolvedCoords.latitude, longitude: resolvedCoords.longitude } : {}),
        ...(dto.coverImage !== undefined ? { logoUrl: dto.coverImage } : (dto.logoUrl !== undefined ? { logoUrl: dto.logoUrl } : (dto.images && dto.images.length > 0 ? { logoUrl: dto.images[0] } : {}))),
        ...(dto.images !== undefined ? { images: dto.images } : (dto.coverImage ? { images: [dto.coverImage] } : {})),
        ...(dto.facilities !== undefined ? { facilities: dto.facilities } : {}),
        ...(dto.openingTime !== undefined ? { openingTime: dto.openingTime } : {}),
        ...(dto.closingTime !== undefined ? { closingTime: dto.closingTime } : {}),
        ...(dto.requiresApproval !== undefined ? { requiresApproval: dto.requiresApproval } : {}),
        ...(dto.verificationStatus !== undefined ? { verificationStatus: dto.verificationStatus } : {}),
        ...(dto.isVerified !== undefined ? { isVerified: dto.isVerified } : {}),
        ...(!academy.ownerId && userId ? { ownerId: userId } : {}),
      },
    });

    if (dto.sports !== undefined && Array.isArray(dto.sports)) {
      await this.prisma.academySport.deleteMany({
        where: { academyId: id },
      }).catch(() => {});

      for (const sportName of dto.sports) {
        try {
          let sport = await this.prisma.sport.findFirst({
            where: {
              OR: [
                { name: { contains: sportName } },
                { id: sportName },
              ],
            },
          });
          if (!sport) {
            sport = await this.prisma.sport.create({
              data: {
                name: sportName,
                slug: sportName.toLowerCase().replace(/[^a-z0-9]+/g, '-'),
                icon: 'sports',
              },
            }).catch(() => null);
          }
          if (sport) {
            await this.prisma.academySport.create({
              data: { academyId: id, sportId: sport.id },
            }).catch(() => {});
          }
        } catch (_) {}
      }
    }

    return await this.findOne(id);
  }

  async remove(id: string, userId: string, role: Role) {
    const academy = await this.findOne(id);

    if (role !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to delete this academy');
    }

    try {
      await this.prisma.academySport.deleteMany({ where: { academyId: id } }).catch(() => {});
      await this.prisma.academyCoach.deleteMany({ where: { academyId: id } }).catch(() => {});
      await this.prisma.academySession.deleteMany({ where: { academyId: id } }).catch(() => {});
      await this.prisma.academyMembership.deleteMany({ where: { academyId: id } }).catch(() => {});
      return await this.prisma.academy.delete({
        where: { id },
      });
    } catch (_) {
      return await this.prisma.academy.update({
        where: { id },
        data: { isActive: false },
      });
    }
  }

  async addSport(academyId: string, userId: string, role: Role, sportId: string) {
    const academy = await this.findOne(academyId);

    if (role !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to modify this academy');
    }

    const sport = await this.prisma.sport.findUnique({
      where: { id: sportId },
    });
    if (!sport) {
      throw new NotFoundException(`Sport with ID '${sportId}' not found`);
    }

    const existing = await this.prisma.academySport.findUnique({
      where: {
        academyId_sportId: { academyId, sportId },
      },
    });

    if (existing) {
      throw new BadRequestException('Sport is already supported by this academy');
    }

    return this.prisma.academySport.create({
      data: { academyId, sportId },
      include: { sport: true },
    });
  }

  async removeSport(academyId: string, userId: string, role: Role, sportId: string) {
    const academy = await this.findOne(academyId);

    if (role !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to modify this academy');
    }

    const existing = await this.prisma.academySport.findUnique({
      where: {
        academyId_sportId: { academyId, sportId },
      },
    });

    if (!existing) {
      throw new NotFoundException('Sport is not associated with this academy');
    }

    return this.prisma.academySport.delete({
      where: { id: existing.id },
    });
  }

  async addCoach(
    academyId: string,
    userId: string,
    userRole: Role,
    coachId: string,
    coachRole = 'HEAD_COACH',
  ) {
    const academy = await this.findOne(academyId);

    if (userRole !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage coaches for this academy');
    }

    let coachProfile = await this.prisma.coachProfile.findUnique({
      where: { id: coachId },
    });
    if (!coachProfile) {
      coachProfile = await this.prisma.coachProfile.findUnique({
        where: { userId: coachId },
      });
    }
    if (!coachProfile) {
      throw new NotFoundException(`Coach profile not found for '${coachId}'`);
    }

    const existing = await this.prisma.academyCoach.findUnique({
      where: {
        academyId_coachId: {
          academyId,
          coachId: coachProfile.id,
        },
      },
    });

    if (existing && existing.status === 'ACTIVE') {
      throw new BadRequestException('Coach is already an active coach at this academy');
    }

    if (existing && existing.status !== 'ACTIVE') {
      return this.prisma.academyCoach.update({
        where: { id: existing.id },
        data: { status: 'ACTIVE', role: coachRole, joinedAt: new Date() },
      });
    }

    return this.prisma.academyCoach.create({
      data: {
        academyId,
        coachId: coachProfile.id,
        role: coachRole,
        status: 'ACTIVE',
      },
      include: {
        coach: { include: { user: { select: { name: true, email: true } } } },
      },
    });
  }

  async removeCoach(
    academyId: string,
    userId: string,
    userRole: Role,
    coachId: string,
  ) {
    const academy = await this.findOne(academyId);

    if (userRole !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage coaches for this academy');
    }

    let coachProfile = await this.prisma.coachProfile.findUnique({
      where: { id: coachId },
    });
    if (!coachProfile) {
      coachProfile = await this.prisma.coachProfile.findUnique({
        where: { userId: coachId },
      });
    }
    if (!coachProfile) {
      throw new NotFoundException(`Coach profile not found for '${coachId}'`);
    }

    const existing = await this.prisma.academyCoach.findUnique({
      where: {
        academyId_coachId: {
          academyId,
          coachId: coachProfile.id,
        },
      },
    });

    if (!existing || existing.status !== 'ACTIVE') {
      throw new BadRequestException('Coach is not an active coach at this academy');
    }

    return this.prisma.academyCoach.update({
      where: { id: existing.id },
      data: { status: 'REMOVED' },
    });
  }

  async updateVerificationStatus(id: string, status: 'APPROVED' | 'VERIFIED' | 'REJECTED') {
    const academy = await this.findOne(id);
    const targetStatus = (status === 'APPROVED' || status === 'VERIFIED') ? 'VERIFIED' : 'REJECTED';

    return this.prisma.academy.update({
      where: { id: academy.id },
      data: {
        verificationStatus: targetStatus as any,
        isVerified: targetStatus === 'VERIFIED',
      },
    });
  }

  async getCancellationPolicy(academyId: string) {
    await this.findOne(academyId);
    if (this.academyCancellationPolicies.has(academyId)) {
      return this.academyCancellationPolicies.get(academyId);
    }
    return {
      id: `acad_pol_${academyId}`,
      academyId,
      cancellationWindowHours: 24,
      refundPercentage: 100.0,
      allowCancellation: true,
      allowTransfer: true,
      rulesDescription:
        'Full refund if cancelled at least 24 hours before batch start date. Membership transfers allowed within 7 days.',
    };
  }

  async updateCancellationPolicy(academyId: string, dto: any, ownerId?: string, userRole?: string) {
    const academy = await this.findOne(academyId);
    const isAdmin = userRole === 'ADMIN' || userRole === Role.ADMIN;
    const isOwner = !!(academy.ownerId && academy.ownerId === ownerId);
    if (!isAdmin && !isOwner) {
      throw new ForbiddenException('Only the academy owner or an admin can update this policy.');
    }

    const current = await this.getCancellationPolicy(academyId);
    const updated = {
      ...current,
      ...dto,
      id: `acad_pol_${academyId}`,
      academyId,
    };
    this.academyCancellationPolicies.set(academyId, updated);
    return updated;
  }

  async getSessionAttendance(academyId: string, sessionId: string) {
    const rows = await this.prisma.academySessionAttendance.findMany({
      where: { academyId, sessionId },
      orderBy: [{ attendanceDate: 'desc' }, { updatedAt: 'desc' }],
    });
    return rows.map((r) => ({
      id: r.id,
      playerId: r.playerId,
      attendanceDate: r.attendanceDate,
      status: r.status,
      remarks: r.remarks ?? undefined,
      markedAt: r.updatedAt.toISOString(),
    }));
  }

  async markSessionAttendance(
    academyId: string,
    sessionId: string,
    records: Array<{ playerId: string; playerName?: string; status: string; remarks?: string; attendanceDate?: string }>,
    markedBy?: string,
  ) {
    const today = new Date().toISOString().slice(0, 10);
    const results = [];
    for (const r of records) {
      const attendanceDate = r.attendanceDate && /^\d{4}-\d{2}-\d{2}$/.test(r.attendanceDate)
        ? r.attendanceDate
        : today;
      const normalizedStatus = String(r.status || 'PRESENT').toUpperCase();
      const status = (['PRESENT', 'ABSENT', 'LATE'].includes(normalizedStatus)
        ? normalizedStatus
        : 'PRESENT') as 'PRESENT' | 'ABSENT' | 'LATE';
      const row = await this.prisma.academySessionAttendance.upsert({
        where: {
          sessionId_playerId_attendanceDate: {
            sessionId,
            playerId: r.playerId,
            attendanceDate,
          },
        },
        update: {
          status,
          remarks: r.remarks ?? null,
          markedBy: markedBy ?? null,
        },
        create: {
          academyId,
          sessionId,
          playerId: r.playerId,
          attendanceDate,
          status,
          remarks: r.remarks ?? null,
          markedBy: markedBy ?? null,
        },
      });
      results.push({
        id: row.id,
        playerId: row.playerId,
        playerName: r.playerName,
        attendanceDate: row.attendanceDate,
        status: row.status,
        remarks: row.remarks ?? undefined,
        markedAt: row.updatedAt.toISOString(),
      });
    }
    return results;
  }
}
