import { CreatePlayerGoalDto } from './dto/create-player-goal.dto';
import * as fs from 'fs';
import * as path from 'path';
import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { PlayerFilterDto } from './dto/player-filter.dto';

@Injectable()
export class PlayersService {
  constructor(private readonly prisma: PrismaService) {}

  private generatePlayerCode(): string {
    const randomNum = Math.floor(10000 + Math.random() * 90000);
    return `PX${randomNum}`;
  }

  private async ensurePlayerCode(profile: any) {
    if (!profile.playerCode || /^PX-IND-/i.test(profile.playerCode)) {
      let code = this.generatePlayerCode();
      for (let attempt = 0; attempt < 10; attempt++) {
        const exists = await this.prisma.playerProfile.findFirst({
          where: { playerCode: code },
          select: { id: true },
        });
        if (!exists) break;
        code = attempt < 5
          ? this.generatePlayerCode()
          : `PX${Math.floor(100000 + Math.random() * 900000)}`;
      }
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

  async updatePreferredSport(userId: string, preferredSport: string) {
    const value = preferredSport.trim() || null;
    return this.prisma.playerProfile.upsert({
      where: { userId },
      update: { preferredSport: value },
      create: { userId, preferredSport: value },
    });
  }

  async searchPlayers(q?: string) {
    const searchStr = (q || '').trim();
    const where: any = {
      user: {
        role: { not: 'ADMIN' },
      },
    };

    if (searchStr) {
      where.OR = [
        { playerCode: { contains: searchStr } },
        { user: { name: { contains: searchStr } } },
        { user: { mobile: { contains: searchStr } } },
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
        playerCode: ensured.playerCode || `PX${ensured.id.substring(0, 5).toUpperCase()}`,
        name: ensured.user?.name || 'Registered Player',
        profileImage: ensured.profileImage || null,
        preferredSport: ensured.preferredSport || null,
        primaryPosition: ensured.primaryPosition || null,
        isVerified: ensured.user?.isVerified ?? true,
        registered: true,
      });
    }

    return results;
  }

  async updateAvatar(userId: string, imageBase64: string) {
    const raw = (imageBase64 || '').trim();
    const match = raw.match(/^data:image\/(png|jpeg|jpg|webp);base64,(.+)$/i);
    if (!match) {
      throw new NotFoundException('Invalid base64 image format');
    }
    const ext = match[1].toLowerCase() === 'jpeg' ? 'jpg' : match[1].toLowerCase();
    const buffer = Buffer.from(match[2], 'base64');
    const dir = path.join(process.cwd(), 'uploads', 'avatars');
    fs.mkdirSync(dir, { recursive: true });
    const filename = `avatar-${userId}.${ext}`;
    fs.writeFileSync(path.join(dir, filename), buffer);
    const relativeUrl = `/uploads/avatars/${filename}`;

    return this.prisma.playerProfile.upsert({
      where: { userId },
      update: { profileImage: relativeUrl },
      create: {
        userId,
        profileImage: relativeUrl,
      },
    });
  }

  async findAll(filter: PlayerFilterDto) {
    const page = parseInt(filter.page || '1', 10) || 1;
    const limit = parseInt(filter.limit || '20', 10) || 20;
    const skip = (page - 1) * limit;

    const where: any = {
      user: {
        role: { not: 'ADMIN' },
      },
    };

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
    const profile = await this.prisma.playerProfile.findFirst({
      where: {
        OR: [{ id: identifier }, { userId: identifier }, { playerCode: identifier }],
      },
      include: {
        user: {
          select: {
            id: true,
            name: true,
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
    return this.prisma.playerMatchStatistic.findMany({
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
    const matchStats = await this.prisma.playerMatchStatistic.findMany({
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
  async getPerformanceOverview(playerIdOrUserId: string, sportId?: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    const whereClause: any = { playerId: profile.id };
    if (sportId && sportId !== 'all') {
      whereClause.sportId = sportId;
    }

    const [statsList, matchStats, allSports, achievements, goals] = await Promise.all([
      this.prisma.playerStatistic.findMany({
        where: whereClause,
        include: { sport: true },
      }),
      this.prisma.playerMatchStatistic.findMany({
        where: whereClause,
        include: {
          match: {
            include: {
              matchTeams: { include: { team: true } },
              tournament: { select: { id: true, name: true } },
            },
          },
          team: true,
          sport: true,
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.sport.findMany({
        where: { isActive: true },
      }),
      this.prisma.playerAchievement.findMany({
        where: { playerId: profile.id },
        include: {
          achievement: { include: { sport: true } },
        },
        orderBy: { claimedAt: 'desc' },
      }),
      this.prisma.playerPerformanceGoal.findMany({
        where: { playerId: profile.id },
        include: { sport: true },
        orderBy: { createdAt: 'desc' },
      }),
    ]);

    const totalMatches = matchStats.length;
    const wins = matchStats.filter((m) => m.isWinner).length;
    const draws = matchStats.filter((m) => !m.isWinner && m.match?.matchTeams?.length === 2 && m.match.matchTeams[0].score === m.match.matchTeams[1].score).length;
    const losses = Math.max(0, totalMatches - wins - draws);
    const winPercentage = totalMatches > 0 ? parseFloat(((wins / totalMatches) * 100).toFixed(1)) : 0;

    // Recent form (last 5 completed matches)
    const recentForm = matchStats.slice(0, 5).map((m) => (m.isWinner ? 'W' : 'L'));

    // Performance trends over time (for visual graphs)
    const trends = matchStats.slice(0, 15).reverse().map((m) => ({
      matchId: m.matchId,
      title: m.match?.title || 'Match',
      date: m.match?.scheduledAt || m.createdAt,
      runs: m.runs,
      wickets: m.wickets,
      goals: m.goals,
      points: m.points,
      isWinner: m.isWinner,
    }));

    // Participated sports list
    const sportsParticipatedIds = new Set(matchStats.map((m) => m.sportId).filter(Boolean));
    const sportsParticipated = allSports.filter((s) => sportsParticipatedIds.has(s.id));

    // Total metric aggregations
    const totalRuns = matchStats.reduce((acc, m) => acc + m.runs, 0);
    const totalWickets = matchStats.reduce((acc, m) => acc + m.wickets, 0);
    const totalGoals = matchStats.reduce((acc, m) => acc + m.goals, 0);
    const totalPoints = matchStats.reduce((acc, m) => acc + m.points, 0);

    return {
      playerId: profile.id,
      userId: profile.userId,
      name: profile.user?.name || 'Player',
      playerCode: profile.playerCode,
      profileImage: profile.profileImage || profile.user?.profileImage,
      preferredSport: profile.preferredSport,
      totalMatches,
      wins,
      losses,
      draws,
      winPercentage,
      recentForm,
      totalRuns,
      totalWickets,
      totalGoals,
      totalPoints,
      sportsParticipated,
      sportStatistics: statsList,
      recentMatches: matchStats.slice(0, 10).map((m) => {
        const opponentTeam = m.match?.matchTeams?.find((mt: any) => mt.teamId !== m.teamId)?.team;
        return {
          id: m.id,
          matchId: m.matchId,
          matchTitle: m.match?.title || 'Official Match',
          date: m.match?.scheduledAt || m.createdAt,
          venue: m.match?.venue || 'Sports Arena',
          tournament: m.match?.tournament?.name || null,
          teamName: m.team?.name || 'My Team',
          opponentName: opponentTeam?.name || 'Opponent',
          isWinner: m.isWinner,
          result: m.isWinner ? 'WON' : 'LOST',
          runs: m.runs,
          ballsFaced: m.ballsFaced,
          fours: m.fours,
          sixes: m.sixes,
          strikeRate: m.strikeRate,
          wickets: m.wickets,
          oversBowled: m.oversBowled,
          runsConceded: m.runsConceded,
          economyRate: m.economyRate,
          goals: m.goals,
          assists: m.assists,
          points: m.points,
          setsWon: m.setsWon,
          setsLost: m.setsLost,
          isPlayerOfMatch: m.isPlayerOfMatch,
          dismissalText: m.dismissalText,
          sportName: m.sport?.name || 'Sport',
        };
      }),
      trends,
      achievements: achievements.map((a) => ({
        id: a.id,
        achievementId: a.achievementId,
        title: a.achievement.name,
        description: a.achievement.description,
        icon: a.achievement.icon || 'trophy',
        sport: a.achievement.sport?.name || 'Universal',
        claimedAt: a.claimedAt,
      })),
      goals: goals.map((g) => ({
        id: g.id,
        title: g.title,
        sport: g.sport?.name || 'All Sports',
        goalType: g.goalType,
        targetValue: g.targetValue,
        currentValue: g.currentValue,
        unit: g.unit,
        progressPercent: Math.min(100, Math.round((g.currentValue / Math.max(1, g.targetValue)) * 100)),
        status: g.status,
        deadline: g.deadline,
      })),
    };
  }

  async getPlayerMatchHistory(playerIdOrUserId: string, page = 1, limit = 20) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    const skip = (Math.max(1, page) - 1) * limit;

    const [data, total] = await Promise.all([
      this.prisma.playerMatchStatistic.findMany({
        where: { playerId: profile.id },
        skip,
        take: limit,
        include: {
          match: {
            include: {
              matchTeams: { include: { team: true } },
              tournament: { select: { id: true, name: true } },
              sport: true,
            },
          },
          team: true,
          sport: true,
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.playerMatchStatistic.count({
        where: { playerId: profile.id },
      }),
    ]);

    return {
      data: data.map((m) => {
        const opponentTeam = m.match?.matchTeams?.find((mt: any) => mt.teamId !== m.teamId)?.team;
        return {
          id: m.id,
          matchId: m.matchId,
          title: m.match?.title,
          date: m.match?.scheduledAt || m.createdAt,
          venue: m.match?.venue,
          tournament: m.match?.tournament?.name,
          sportName: m.sport?.name || m.match?.sport?.name || 'Sport',
          teamName: m.team?.name,
          opponentName: opponentTeam?.name || 'Opponent',
          isWinner: m.isWinner,
          runs: m.runs,
          ballsFaced: m.ballsFaced,
          fours: m.fours,
          sixes: m.sixes,
          strikeRate: m.strikeRate,
          wickets: m.wickets,
          oversBowled: m.oversBowled,
          runsConceded: m.runsConceded,
          economyRate: m.economyRate,
          goals: m.goals,
          assists: m.assists,
          points: m.points,
          setsWon: m.setsWon,
          setsLost: m.setsLost,
          touchPoints: m.touchPoints,
          tacklePoints: m.tacklePoints,
          isPlayerOfMatch: m.isPlayerOfMatch,
          dismissalText: m.dismissalText,
          customStats: m.customStats,
        };
      }),
      meta: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit) || 1,
      },
    };
  }

  async getPlayerGoals(playerIdOrUserId: string) {
    const profile = await this.getPlayerProfile(playerIdOrUserId);
    const goals = await this.prisma.playerPerformanceGoal.findMany({
      where: { playerId: profile.id },
      include: { sport: true },
      orderBy: { createdAt: 'desc' },
    });

    return goals.map((g) => ({
      id: g.id,
      title: g.title,
      sport: g.sport?.name || 'All Sports',
      goalType: g.goalType,
      targetValue: g.targetValue,
      currentValue: g.currentValue,
      unit: g.unit,
      progressPercent: Math.min(100, Math.round((g.currentValue / Math.max(1, g.targetValue)) * 100)),
      status: g.status,
      deadline: g.deadline,
      createdAt: g.createdAt,
    }));
  }

 async createPlayerGoal(
  playerIdOrUserId: string,
  dto: CreatePlayerGoalDto,
) {
  const profile = await this.getPlayerProfile(playerIdOrUserId);

  return this.prisma.playerPerformanceGoal.create({
    data: {
      playerId: profile.id,
      sportId: dto.sportId ?? null,
      title: dto.title.trim(),
      goalType: dto.goalType?.trim().toUpperCase() || 'RUNS',
      targetValue: dto.targetValue,
      currentValue: 0,
      unit: dto.unit?.trim() || 'count',
      deadline: dto.deadline ? new Date(dto.deadline) : null,
      status: 'IN_PROGRESS',
    },
    include: { sport: true },
  });
}
  async getPublicProfile(playerIdOrCode: string) {
    const profile = await this.getPlayerProfile(playerIdOrCode);
    const overview = await this.getPerformanceOverview(profile.id);

    return {
      playerId: profile.id,
      playerCode: profile.playerCode,
      name: profile.user?.name || 'Player',
      bio: profile.bio,
      profileImage: profile.profileImage || profile.user?.profileImage,
      preferredSport: profile.preferredSport,
      primaryPosition: profile.primaryPosition,
      city: profile.city || profile.user?.city,
      state: profile.state || profile.user?.state,
      totalMatches: overview.totalMatches,
      wins: overview.wins,
      winPercentage: overview.winPercentage,
      recentForm: overview.recentForm,
      sportsParticipated: overview.sportsParticipated,
      sportStatistics: overview.sportStatistics,
      achievements: overview.achievements,
      recentMatches: overview.recentMatches.slice(0, 5),
    };
  }

}
