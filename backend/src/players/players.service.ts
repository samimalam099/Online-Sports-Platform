import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { PlayerFilterDto } from './dto/player-filter.dto';

@Injectable()
export class PlayersService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(filter: PlayerFilterDto) {
    const page = parseInt(filter.page || '1', 10) || 1;
    const limit = parseInt(filter.limit || '20', 10) || 20;
    const skip = (page - 1) * limit;

    const where: any = {};

    if (filter.city) {
      where.city = { contains: filter.city };
    }
    if (filter.state) {
      where.state = { contains: filter.state };
    }
    if (filter.experience) {
      where.experience = filter.experience;
    }
    if (filter.sport) {
      where.preferredSport = { contains: filter.sport };
    }
    if (filter.search) {
      where.OR = [
        { bio: { contains: filter.search } },
        { user: { name: { contains: filter.search } } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.playerProfile.findMany({
        where,
        skip,
        take: limit,
        include: {
          user: {
            select: {
              id: true,
              name: true,
              email: true,
              mobile: true,
              role: true,
              isActive: true,
              isVerified: true,
            },
          },
          achievements: {
            include: {
              achievement: { include: { sport: true } },
            },
          },
          statistics: {
            include: { sport: true },
          },
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.playerProfile.count({ where }),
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

  async getPlayerProfile(identifier: string) {
    let profile = await this.prisma.playerProfile.findFirst({
      where: {
        OR: [{ id: identifier }, { userId: identifier }],
      },
      include: {
        user: {
          select: {
            id: true,
            name: true,
            email: true,
            mobile: true,
            role: true,
            isActive: true,
            isVerified: true,
          },
        },
        achievements: {
          include: {
            achievement: {
              include: { sport: true },
            },
          },
        },
        statistics: {
          include: { sport: true },
        },
        teamMemberships: {
          include: { team: { include: { sport: true } } },
        },
      },
    });

    if (!profile) {
      const user = await this.prisma.user.findUnique({
        where: { id: identifier },
      });
      if (user) {
        profile = await this.prisma.playerProfile.create({
          data: {
            userId: user.id,
            bio: 'Sports Enthusiast & Player',
          },
          include: {
            user: {
              select: {
                id: true,
                name: true,
                email: true,
                mobile: true,
                role: true,
                isActive: true,
                isVerified: true,
              },
            },
            achievements: {
              include: { achievement: { include: { sport: true } } },
            },
            statistics: { include: { sport: true } },
            teamMemberships: {
              include: { team: { include: { sport: true } } },
            },
          },
        });
      }
    }

    if (!profile) {
      throw new NotFoundException(`Player profile not found for identifier '${identifier}'`);
    }

    return profile;
  }

  async getPlayerStatistics(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    return this.prisma.playerStatistic.findMany({
      where: { playerId: profile.id },
      include: { sport: true },
    });
  }
}
