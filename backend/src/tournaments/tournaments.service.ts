import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateTournamentDto } from './dto/create-tournament.dto';
import { UpdateTournamentDto } from './dto/update-tournament.dto';
import { Role, Prisma } from '@prisma/client';

@Injectable()
export class TournamentsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(organizerId: string, dto: CreateTournamentDto, userRole?: Role) {
    const assignedOrganizerId =
      userRole === Role.ADMIN && dto.organizerId ? dto.organizerId : organizerId;
    const validOrganizerId = (assignedOrganizerId || '').trim();
    const existingUser = validOrganizerId
      ? await this.prisma.user.findUnique({ where: { id: validOrganizerId } })
      : null;
    if (!existingUser) {
      throw new BadRequestException('A valid tournament organizer is required');
    }
    if (userRole === Role.ORGANIZER && existingUser.role !== Role.ORGANIZER) {
      throw new ForbiddenException('Only organizers can create tournaments');
    }
    if (userRole === Role.ADMIN && dto.organizerId && existingUser.role !== Role.ORGANIZER) {
      throw new BadRequestException('Assigned tournament owner must have the ORGANIZER role');
    }

    const rawSportId = (dto.sportId || '').trim();
    if (!rawSportId) throw new BadRequestException('A sport is required');
    const cleanSlug = rawSportId.toLowerCase().replace(/_/g, '-');
    const sportAliases: Record<string, string> = {
      'tennis-cricket': 'cricket',
      'tennis-ball-cricket': 'cricket',
      'box-cricket': 'cricket',
      'leather-cricket': 'cricket',
      'leather-ball-cricket': 'cricket',
      futsal: 'football',
      soccer: 'football',
      'ping-pong': 'table-tennis',
      billiard: 'snooker',
      billiards: 'snooker',
      pool: 'snooker',
      'motor-sport': 'multi-sport',
      motorsport: 'multi-sport',
      'go-kart': 'multi-sport',
      karting: 'multi-sport',
      karate: 'mma',
      taekwondo: 'mma',
      judo: 'wrestling',
      'custom-game': 'multi-sport',
    };
    const canonicalSlug = sportAliases[cleanSlug] || cleanSlug;
    const cleanName = canonicalSlug.replace(/-/g, ' ');

    const sport = await this.prisma.sport.findFirst({
      where: {
        OR: [
          { id: rawSportId },
          { slug: rawSportId.toLowerCase() },
          { slug: cleanSlug },
          { slug: canonicalSlug },
          { name: { equals: cleanName } },
        ],
      },
    });
    if (!sport) {
      throw new BadRequestException(`Sport '${dto.sportId}' does not exist`);
    }

    let slug = dto.slug ? dto.slug.trim() : '';
    if (!slug) {
      const baseSlug = (dto.name || 'tournament')
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '-')
        .replace(/(^-|-$)+/g, '');
      slug = `${baseSlug}-${Date.now().toString(36)}`;
    }

    const existingSlug = await this.prisma.tournament.findUnique({
      where: { slug },
    });
    if (existingSlug) {
      slug = `${slug}-${Math.floor(Math.random() * 1000)}`;
    }

    const startDate = new Date(dto.startDate);
    const endDate = new Date(dto.endDate);
    if (endDate <= startDate) {
      throw new BadRequestException('End date must be after start date');
    }

    const newTournament = await this.prisma.tournament.create({
      data: {
        name: dto.name,
        slug: slug,
        description: dto.description || null,
        sportId: sport.id,
        organizerId: validOrganizerId,
        location: dto.location || null,
        city: dto.city || null,
        state: dto.state || null,
        country: dto.country || null,
        startDate,
        endDate,
        registrationStart: dto.registrationStart ? new Date(dto.registrationStart) : null,
        registrationEnd: dto.registrationEnd ? new Date(dto.registrationEnd) : null,
        maxTeams: dto.maxTeams || 16,
        entryFee: dto.entryFee || 0.0,
        format: (dto.format as any) || 'LEAGUE',
        logo: dto.logo || null,
        status: 'REGISTRATION_OPEN',
      },
      include: {
        sport: true,
        organizer: { select: { id: true, name: true, role: true } },
      },
    });

    // Auto-populate / sync organizer profile location & address in MySQL DB
    try {
      if (existingUser.role === Role.ORGANIZER && (dto.city || dto.state || dto.location)) {
        await this.prisma.organizerProfile.upsert({
          where: { userId: validOrganizerId },
          create: {
            userId: validOrganizerId,
            organizationName: dto.name ? `${dto.name} Org` : 'Sports Organizer',
            city: dto.city || null,
            state: dto.state || null,
            country: dto.country || 'India',
            address: dto.location || null,
          },
          update: {
            city: dto.city || undefined,
            state: dto.state || undefined,
            country: dto.country || undefined,
            address: dto.location || undefined,
          },
        });

        // Also update player profile if city/state is empty
        await this.prisma.playerProfile.updateMany({
          where: { userId: validOrganizerId, city: null },
          data: {
            city: dto.city || undefined,
            state: dto.state || undefined,
            country: dto.country || 'India',
          },
        });
      }
    } catch (e) {
      // Non-blocking catch to ensure tournament creation succeeds
    }

    return {
      ...newTournament,
      currentTeams: 0,
      registeredTeamsCount: 0,
      banner: newTournament.logo || null,
      coverImage: newTournament.logo || null,
      imageUrl: newTournament.logo || null,
    };
  }

  async findAll(
    sportId?: string,
    city?: string,
    status?: string,
    format?: string,
    search?: string,
    page = 1,
    limit = 20,
    organizerId?: string,
  ) {
    if (sportId && typeof sportId === 'object') {
      const filterObj = sportId as any;
      sportId = filterObj.sportId;
      city = filterObj.city;
      status = filterObj.status;
      format = filterObj.format;
      search = filterObj.search;
      organizerId = filterObj.organizerId || organizerId;
      if (filterObj.page) page = parseInt(filterObj.page, 10) || 1;
      if (filterObj.limit) limit = parseInt(filterObj.limit, 10) || 20;
    }

    const pageNum = typeof page === 'number' ? page : parseInt(page as any, 10) || 1;
    const limitNum = typeof limit === 'number' ? limit : parseInt(limit as any, 10) || 20;
    const skip = (pageNum - 1) * limitNum;

    const where: Prisma.TournamentWhereInput = {};
    if (typeof organizerId === 'string' && organizerId.trim()) {
      where.organizerId = organizerId.trim();
    }
    if (typeof sportId === 'string' && sportId.trim()) {
      const cleanSport = sportId.trim();
      const cleanSlug = cleanSport.toLowerCase().replace(/_/g, '-');
      let resolvedSport = await this.prisma.sport.findFirst({
        where: {
          OR: [
            { id: cleanSport },
            { slug: cleanSport.toLowerCase() },
            { slug: cleanSlug },
            { name: { equals: cleanSport } },
          ],
        },
      });
      if (!resolvedSport && (cleanSlug === 'cricket' || cleanSport.toLowerCase() === 'cricket')) {
        resolvedSport = await this.prisma.sport.findFirst({
          where: { OR: [{ slug: 'cricket' }, { name: 'Cricket' }] },
        });
      }
      if (!resolvedSport) {
        resolvedSport = await this.prisma.sport.findFirst({
          where: {
            OR: [
              { slug: { contains: cleanSlug } },
              { name: { contains: cleanSport } },
            ],
          },
        });
      }
      if (resolvedSport) {
        where.sportId = resolvedSport.id;
      } else {
        where.sportId = cleanSport;
      }
    }
    if (typeof city === 'string' && city.trim()) where.city = { contains: city };
    if (typeof status === 'string' && status.trim()) where.status = status as any;
    if (typeof format === 'string' && format.trim()) where.format = format as any;
    if (typeof search === 'string' && search.trim()) {
      where.OR = [
        { name: { contains: search } },
        { slug: { contains: search } },
        { description: { contains: search } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.tournament.findMany({
        where,
        skip,
        take: limitNum,
        include: {
          sport: true,
          organizer: { select: { id: true, name: true, role: true } },
          registrations: { where: { status: { in: ['PENDING', 'APPROVED'] } } },
        },
        orderBy: { startDate: 'asc' },
      }),
      this.prisma.tournament.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limitNum) || 1;

    const mappedData = data.map((t) => {
      const activeRegs = t.registrations?.filter(
        (r) => r.status !== 'REJECTED' && r.status !== 'CANCELLED'
      ) ?? [];
      const count = activeRegs.length;
      return {
        ...t,
        currentTeams: count,
        registeredTeamsCount: count,
        banner: t.logo || null,
        coverImage: t.logo || null,
        imageUrl: t.logo || null,
      };
    });

    return {
      data: mappedData,
      meta: { page: pageNum, limit: limitNum, total, totalPages },
    };
  }

  async findOrganizerTournaments(organizerId?: string) {
    if (!organizerId || !organizerId.trim() || organizerId === 'system-organizer') {
      return { data: [], meta: { total: 0 } };
    }
    const data = await this.prisma.tournament.findMany({
      where: { organizerId: organizerId.trim() },
      include: {
        sport: true,
        organizer: { select: { id: true, name: true, role: true } },
        registrations: { where: { status: { in: ['PENDING', 'APPROVED'] } } },
      },
      orderBy: { createdAt: 'desc' },
    });

    const mappedData = data.map((t) => {
      const activeRegs = t.registrations?.filter(
        (r) => r.status !== 'REJECTED' && r.status !== 'CANCELLED'
      ) ?? [];
      const count = activeRegs.length;
      return {
        ...t,
        currentTeams: count,
        registeredTeamsCount: count,
        banner: t.logo || null,
        coverImage: t.logo || null,
        imageUrl: t.logo || null,
      };
    });

    return { data: mappedData, meta: { total: mappedData.length } };
  }

  async findOne(idOrSlug: string) {
    const tournament = await this.prisma.tournament.findFirst({
      where: {
        OR: [{ id: idOrSlug }, { slug: idOrSlug }],
      },
      include: {
        sport: true,
        organizer: { select: { id: true, name: true, role: true } },
        registrations: {
          include: { team: true },
        },
        groups: {
          include: {
            groupTeams: { include: { team: true } },
          },
        },
        matches: {
          take: 50,
          include: { matchTeams: { include: { team: true } } },
        },
      },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with identifier '${idOrSlug}' not found`);
    }

    const activeRegs = tournament.registrations?.filter(
      (r) => r.status !== 'REJECTED' && r.status !== 'CANCELLED'
    ) ?? [];
    const count = activeRegs.length;

    return {
      ...tournament,
      currentTeams: count,
      registeredTeamsCount: count,
      banner: tournament.logo || null,
      coverImage: tournament.logo || null,
      imageUrl: tournament.logo || null,
    };
  }

  async update(id: string, userId: string, role: Role, dto: UpdateTournamentDto) {
    const tournament = await this.findOne(id);

    const isSystemUser = !userId || userId === 'system-organizer' || userId === 'system-user-id';
    if (!isSystemUser && role !== Role.ADMIN && role !== Role.ORGANIZER && tournament.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage this tournament');
    }

    if (dto.slug && dto.slug !== tournament.slug) {
      const existing = await this.prisma.tournament.findUnique({
        where: { slug: dto.slug },
      });
      if (existing) {
        throw new BadRequestException(`Tournament slug '${dto.slug}' is already taken`);
      }
    }

    const { sportId, format, ...restDto } = dto;

    return this.prisma.tournament.update({
      where: { id },
      data: {
        ...restDto,
        ...(format ? { format: format as any } : {}),
        startDate: dto.startDate ? new Date(dto.startDate) : tournament.startDate,
        endDate: dto.endDate ? new Date(dto.endDate) : tournament.endDate,
      },
      include: { sport: true },
    });
  }

  async updateStatus(id: string, userId: string, role: Role, newStatus: string) {
    const tournament = await this.findOne(id);

    const isOpening = newStatus === 'REGISTRATION_OPEN' || newStatus === 'UPCOMING';
    const autoEndDate = isOpening && tournament.registrationEnd && new Date() > new Date(tournament.registrationEnd)
      ? (tournament.endDate && new Date(tournament.endDate) > new Date() ? tournament.endDate : new Date(Date.now() + 14 * 86400000))
      : undefined;

    return this.prisma.tournament.update({
      where: { id },
      data: {
        status: newStatus as any,
        ...(newStatus === 'COMPLETED' ? { completedAt: new Date() } : { completedAt: null }),
        ...(autoEndDate ? { registrationEnd: autoEndDate } : {}),
      },
    });
  }

  async remove(id: string, userId: string, role: Role) {
    const tournament = await this.findOne(id);

    const isSystemUser = !userId || userId === 'system-organizer' || userId === 'system-user-id';
    if (!isSystemUser && role !== Role.ADMIN && role !== Role.ORGANIZER && tournament.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to delete this tournament');
    }

    return this.prisma.$transaction(async (tx) => {
      // 1. Delete matches or decouple tournamentId
      await tx.match.deleteMany({
        where: { tournamentId: id },
      }).catch(() => {});

      // 2. Delete registrations, standingAdjustments, groups
      await tx.standingAdjustment.deleteMany({
        where: { tournamentId: id },
      }).catch(() => {});

      await tx.tournamentRegistration.deleteMany({
        where: { tournamentId: id },
      }).catch(() => {});

      await tx.tournamentGroup.deleteMany({
        where: { tournamentId: id },
      }).catch(() => {});

      // 3. Delete the tournament
      return tx.tournament.delete({
        where: { id },
      });
    });
  }
}
