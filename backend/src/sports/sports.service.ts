import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateSportDto } from './dto/create-sport.dto';
import { UpdateSportDto } from './dto/update-sport.dto';

@Injectable()
export class SportsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(
    search?: string,
    activeOnly = true,
    page = 1,
    limit = 20,
  ) {
    const skip = (page - 1) * limit;

    const where: any = {};
    if (activeOnly) {
      where.isActive = true;
    }
    if (search) {
      where.OR = [
        { name: { contains: search } },
        { slug: { contains: search } },
        { description: { contains: search } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.sport.findMany({
        where,
        skip,
        take: limit,
        include: {
          gameRules: {
            where: { isActive: true },
            orderBy: { displayOrder: 'asc' },
          },
          achievements: {
            where: { isActive: true },
          },
        },
        orderBy: { name: 'asc' },
      }),
      this.prisma.sport.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limit) || 1;

    return {
      data,
      meta: {
        page,
        limit,
        total,
        totalPages,
      },
    };
  }

  async findOne(identifier: string) {
    const sport = await this.prisma.sport.findFirst({
      where: {
        OR: [{ id: identifier }, { slug: identifier }],
      },
      include: {
        gameRules: {
          where: { isActive: true },
          orderBy: { displayOrder: 'asc' },
        },
        achievements: {
          where: { isActive: true },
        },
      },
    });

    if (!sport) {
      throw new NotFoundException(`Sport with identifier '${identifier}' not found`);
    }

    return sport;
  }

  async create(dto: CreateSportDto) {
    const existingName = await this.prisma.sport.findUnique({
      where: { name: dto.name },
    });
    if (existingName) {
      throw new BadRequestException(`Sport with name '${dto.name}' already exists`);
    }

    const existingSlug = await this.prisma.sport.findUnique({
      where: { slug: dto.slug },
    });
    if (existingSlug) {
      throw new BadRequestException(`Sport with slug '${dto.slug}' already exists`);
    }

    return this.prisma.sport.create({
      data: dto,
    });
  }

  async update(id: string, dto: UpdateSportDto) {
    await this.findOne(id); // Ensure existence

    if (dto.name) {
      const existingName = await this.prisma.sport.findFirst({
        where: { name: dto.name, NOT: { id } },
      });
      if (existingName) {
        throw new BadRequestException(`Sport name '${dto.name}' is already taken`);
      }
    }

    if (dto.slug) {
      const existingSlug = await this.prisma.sport.findFirst({
        where: { slug: dto.slug, NOT: { id } },
      });
      if (existingSlug) {
        throw new BadRequestException(`Sport slug '${dto.slug}' is already taken`);
      }
    }

    return this.prisma.sport.update({
      where: { id },
      data: dto,
    });
  }

  async remove(id: string) {
    await this.findOne(id);
    return this.prisma.sport.update({
      where: { id },
      data: { isActive: false },
    });
  }

  async getSportsNews(sportId?: string) {
    const news: any[] = [];

    const tournaments = await this.prisma.tournament.findMany({
      where: {
        status: { in: ['UPCOMING', 'REGISTRATION_OPEN', 'ONGOING'] as any },
        ...(sportId ? { sportId } : {}),
      },
      include: { sport: true },
      take: 5,
      orderBy: { startDate: 'asc' },
    });

    for (const t of tournaments) {
      news.push({
        id: `news_trn_${t.id}`,
        title: `🏆 ${t.name}: Registrations & Matches Scheduled`,
        summary: `Tournament scheduled at ${t.city || 'State Arena'}. Entry fee: ₹${t.entryFee}. Max teams: ${t.maxTeams}. Join now with your squad!`,
        sportId: t.sport?.slug || t.sportId || 'cricket',
        source: 'Playxera Tournaments Desk',
        publishedAt: t.createdAt.toISOString(),
        image: 'assets/images/cricket_banner.jpg',
        url: null,
      });
    }

    const matches = await this.prisma.match.findMany({
      where: {
        status: { in: ['COMPLETED', 'LIVE'] as any },
        ...(sportId ? { sportId } : {}),
      },
      include: { sport: true },
      take: 5,
      orderBy: { scheduledAt: 'desc' },
    });

    for (const m of matches) {
      news.push({
        id: `news_match_${m.id}`,
        title: `⚡ Match Update: ${m.title || 'Official League Match'}`,
        summary: `Match at ${m.venue || m.city || 'Playxera Turf'}. View verified player scorecards and statistics on Playxera.`,
        sportId: m.sport?.slug || m.sportId || 'cricket',
        source: 'Playxera Live Feed',
        publishedAt: m.createdAt.toISOString(),
        image: 'assets/images/cricket_banner.jpg',
        url: null,
      });
    }

    if (news.length === 0) {
      news.push({
        id: 'news_general_1',
        title: '🌟 Playxera National Sports Championship 2026 Announced',
        summary: 'Registrations are now open for inter-city Box Cricket, Badminton and Football tournaments with live digital scoring.',
        sportId: 'cricket',
        source: 'Playxera Editorial',
        publishedAt: new Date().toISOString(),
        image: 'assets/images/cricket_banner.jpg',
        url: null,
      });
    }

    return news;
  }
}
