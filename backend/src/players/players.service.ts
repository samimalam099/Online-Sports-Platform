import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { PlayerFilterDto } from './dto/player-filter.dto';

@Injectable()
export class PlayersService {
  constructor(private readonly prisma: PrismaService) {}

  private generatePlayerCode(): string {
    const randomNum = Math.floor(100000 + Math.random() * 900000);
    return `PX-IND-${randomNum}`;
  }

  private async ensurePlayerCode(profile: any) {
    if (!profile.playerCode) {
      const code = this.generatePlayerCode();
      try {
        const updated = await this.prisma.playerProfile.update({
          where: { id: profile.id },
          data: { playerCode: code },
        });
        profile.playerCode = updated.playerCode;
      } catch (_) {
        profile.playerCode = code;
      }
    }
    return profile;
  }

  async searchPlayers(q?: string) {
    const searchStr = (q || '').trim();
    const where: any = {};

    if (searchStr) {
      where.OR = [
        { playerCode: { contains: searchStr } },
        { user: { name: { contains: searchStr } } },
        { user: { mobile: { contains: searchStr } } },
        { user: { email: { contains: searchStr } } },
      ];
    }

    const profiles = await this.prisma.playerProfile.findMany({
      where,
      take: 20,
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
      },
      orderBy: { createdAt: 'desc' },
    });

    const results = [];
    for (const p of profiles) {
      const ensured = await this.ensurePlayerCode(p);
      results.push({
        id: ensured.id,
        userId: ensured.userId,
        playerCode: ensured.playerCode || `PX-IND-${ensured.id.substring(0, 6).toUpperCase()}`,
        name: ensured.user?.name || 'Registered Player',
        mobile: ensured.user?.mobile || '',
        email: ensured.user?.email || '',
        profileImage: ensured.profileImage || null,
        preferredSport: ensured.preferredSport || 'Cricket',
        primaryPosition: ensured.primaryPosition || null,
        isVerified: ensured.user?.isVerified ?? true,
        registered: true,
      });
    }

    return results;
  }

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
        { playerCode: { contains: filter.search } },
        { bio: { contains: filter.search } },
        { user: { name: { contains: filter.search } } },
        { user: { mobile: { contains: filter.search } } },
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

    for (const item of data) {
      await this.ensurePlayerCode(item);
    }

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
        OR: [{ id: identifier }, { userId: identifier }, { playerCode: identifier }],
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
      let user = await this.prisma.user.findUnique({
        where: { id: identifier },
      });
      if (!user) {
        user = await this.prisma.user.findFirst();
      }
      if (user) {
        profile = await this.prisma.playerProfile.findFirst({
          where: { userId: user.id },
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

        if (!profile) {
          profile = await this.prisma.playerProfile.create({
            data: {
              userId: user.id,
              playerCode: this.generatePlayerCode(),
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
    }

    if (!profile) {
      throw new NotFoundException(`Player profile not found for identifier '${identifier}'`);
    }

    return this.ensurePlayerCode(profile);
  }

  async getPlayerStatistics(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    return this.prisma.playerStatistic.findMany({
      where: { playerId: profile.id },
      include: { sport: true },
    });
  }

  async getPlayerMatchStatistics(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    return (this.prisma as any).playerMatchStatistic.findMany({
      where: { playerId: profile.id },
      include: { match: true, team: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  async getPlayerCareerStatistics(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    const careerStats = await this.prisma.playerStatistic.findMany({
      where: { playerId: profile.id },
      include: { sport: true },
    });
    const matchStats = await (this.prisma as any).playerMatchStatistic.findMany({
      where: { playerId: profile.id },
    });

    let totalRuns = 0;
    let totalWickets = 0;
    let totalGoals = 0;
    for (const ms of matchStats) {
      totalRuns += ms.runs;
      totalWickets += ms.wickets;
      totalGoals += ms.goals;
    }

    return {
      playerId: profile.id,
      playerCode: profile.playerCode,
      name: profile.user?.name,
      totalMatches: matchStats.length,
      totalRuns,
      totalWickets,
      totalGoals,
      careerStats,
    };
  }

  async getPlayerTrainingSessions(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    const userId = profile.userId;
    const participants = await this.prisma.sessionParticipant.findMany({
      where: { playerId: userId },
      include: {
        session: {
          include: {
            coach: { include: { user: { select: { id: true, name: true, email: true } } } },
            sport: true,
          },
        },
      },
      orderBy: { joinedAt: 'desc' },
    });
    return participants.map((p) => ({
      id: p.session.id,
      title: p.session.title,
      description: p.session.description,
      date: p.session.date,
      startTime: p.session.startTime,
      endTime: p.session.endTime,
      mode: p.session.mode,
      location: p.session.location,
      status: p.session.status,
      trainingType: p.session.trainingType,
      coachName: p.session.coach?.user?.name || 'Coach',
      sport: p.session.sport?.name || 'General',
      participantStatus: p.status,
      joinedAt: p.joinedAt,
    }));
  }

  async getPlayerPerformances(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    const userId = profile.userId;
    return this.prisma.playerPerformance.findMany({
      where: { playerId: userId },
      include: {
        coach: { include: { user: { select: { id: true, name: true } } } },
        sport: true,
        session: true,
      },
      orderBy: { performanceDate: 'desc' },
    });
  }

  async getPlayerTrainingPlans(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    const userId = profile.userId;
    return this.prisma.trainingPlan.findMany({
      where: { assignedPlayerId: userId },
      include: {
        coach: { include: { user: { select: { id: true, name: true } } } },
        sport: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }
}
