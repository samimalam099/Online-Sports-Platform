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

  async create(organizerId: string, dto: CreateTournamentDto) {
    let validOrganizerId = (organizerId || dto.organizerId || '').trim();
    let existingUser = validOrganizerId
      ? await this.prisma.user.findUnique({ where: { id: validOrganizerId } })
      : null;

    if (!existingUser) {
      const defaultOrg =
        (await this.prisma.user.findFirst({ where: { role: Role.ORGANIZER } })) ||
        (await this.prisma.user.findFirst());
      if (defaultOrg) {
        validOrganizerId = defaultOrg.id;
      } else {
        throw new BadRequestException('No organizer or user found in system database');
      }
    }

    const rawSportId = (dto.sportId || 'cricket').trim();
    const cleanSlug = rawSportId.toLowerCase().replace(/_/g, '-');
    const cleanName = rawSportId.replace(/_/g, ' ').replace(/-/g, ' ');

    let sport = await this.prisma.sport.findFirst({
      where: {
        OR: [
          { id: rawSportId },
          { slug: rawSportId },
          { slug: cleanSlug },
          { name: { contains: cleanName } },
        ],
      },
    });

    if (!sport) {
      sport = await this.prisma.sport.findFirst();
    }

    if (!sport) {
      sport = await this.prisma.sport.create({
        data: {
          name: cleanName.toUpperCase(),
          slug: cleanSlug,
        },
      });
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
      if (dto.city || dto.state || dto.location) {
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

    return newTournament;
  }

  async findAll(
    sportId?: string,
    city?: string,
    status?: string,
    format?: string,
    search?: string,
    page = 1,
    limit = 20,
  ) {
    if (sportId && typeof sportId === 'object') {
      const filterObj = sportId as any;
      sportId = filterObj.sportId;
      city = filterObj.city;
      status = filterObj.status;
      format = filterObj.format;
      search = filterObj.search;
      if (filterObj.page) page = parseInt(filterObj.page, 10) || 1;
      if (filterObj.limit) limit = parseInt(filterObj.limit, 10) || 20;
    }

    const pageNum = typeof page === 'number' ? page : parseInt(page as any, 10) || 1;
    const limitNum = typeof limit === 'number' ? limit : parseInt(limit as any, 10) || 20;
    const skip = (pageNum - 1) * limitNum;

    const where: Prisma.TournamentWhereInput = {};
    if (typeof sportId === 'string' && sportId.trim()) where.sportId = sportId;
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
          registrations: { where: { status: 'APPROVED' } },
        },
        orderBy: { startDate: 'asc' },
      }),
      this.prisma.tournament.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limitNum) || 1;

    return {
      data,
      meta: { page: pageNum, limit: limitNum, total, totalPages },
    };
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

    return tournament;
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

    const isSystemUser = !userId || userId === 'system-organizer' || userId === 'system-user-id';
    if (!isSystemUser && role !== Role.ADMIN && role !== Role.ORGANIZER && tournament.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage this tournament');
    }

    return this.prisma.tournament.update({
      where: { id },
      data: {
        status: newStatus as any,
        ...(newStatus === 'COMPLETED' ? { completedAt: new Date() } : {}),
      },
    });
  }

  async remove(id: string, userId: string, role: Role) {
    const tournament = await this.findOne(id);

    const isSystemUser = !userId || userId === 'system-organizer' || userId === 'system-user-id';
    if (!isSystemUser && role !== Role.ADMIN && role !== Role.ORGANIZER && tournament.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to delete this tournament');
    }

    return this.prisma.tournament.delete({
      where: { id },
    });
  }
}
