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
    const sport = await this.prisma.sport.findUnique({
      where: { id: dto.sportId },
    });
    if (!sport) {
      throw new BadRequestException(`Sport with ID '${dto.sportId}' not found`);
    }

    const existingSlug = await this.prisma.tournament.findUnique({
      where: { slug: dto.slug },
    });
    if (existingSlug) {
      throw new BadRequestException(`Tournament slug '${dto.slug}' is already taken`);
    }

    const startDate = new Date(dto.startDate);
    const endDate = new Date(dto.endDate);
    if (endDate <= startDate) {
      throw new BadRequestException('End date must be after start date');
    }

    return this.prisma.tournament.create({
      data: {
        name: dto.name,
        slug: dto.slug,
        description: dto.description || null,
        sportId: dto.sportId,
        organizerId,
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
    const skip = (page - 1) * limit;

    const where: Prisma.TournamentWhereInput = {};
    if (sportId) where.sportId = sportId;
    if (city) where.city = { contains: city };
    if (status) where.status = status as any;
    if (format) where.format = format as any;
    if (search) {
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
        take: limit,
        include: {
          sport: true,
          organizer: { select: { id: true, name: true, role: true } },
          registrations: { where: { status: 'APPROVED' } },
        },
        orderBy: { startDate: 'asc' },
      }),
      this.prisma.tournament.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limit) || 1;

    return {
      data,
      meta: { page, limit, total, totalPages },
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

    if (role !== Role.ADMIN && tournament.organizerId !== userId) {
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

    if (role !== Role.ADMIN && tournament.organizerId !== userId) {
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

    if (role !== Role.ADMIN && tournament.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to delete this tournament');
    }

    return this.prisma.tournament.delete({
      where: { id },
    });
  }
}
