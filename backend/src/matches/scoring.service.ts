import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  ConflictException,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { ScoringGateway } from './scoring.gateway';
import { ISportScoringStrategy } from './scoring-strategies/sport-scoring.interface';
import { CricketScoringStrategy } from './scoring-strategies/cricket-scoring.strategy';
import { FootballScoringStrategy } from './scoring-strategies/football-scoring.strategy';
import { DefaultSportsScoringStrategy } from './scoring-strategies/default-scoring.strategy';
import { Role } from '@prisma/client';

export interface CreateScoringEventDto {
  teamId?: string;
  playerId?: string;
  secondaryPlayerId?: string;
  gameType?: string;
  eventType: string;
  eventValue?: number;
  period?: string;
  metadata?: any;
  clientEventId?: string;
}

@Injectable()
export class ScoringService {
  private readonly logger = new Logger(ScoringService.name);
  private readonly cricketStrategy = new CricketScoringStrategy();
  private readonly footballStrategy = new FootballScoringStrategy();
  private readonly defaultStrategy = new DefaultSportsScoringStrategy();

  constructor(
    private readonly prisma: PrismaService,
    private readonly scoringGateway: ScoringGateway,
  ) {}

  private getStrategy(gameType?: string): ISportScoringStrategy {
    const type = (gameType || '').toUpperCase();
    if (type.includes('CRICKET')) return this.cricketStrategy;
    if (type.includes('FOOTBALL') || type.includes('SOCCER')) return this.footballStrategy;
    return this.defaultStrategy;
  }

  async createScoringEvent(
    matchId: string,
    scorerId: string,
    userRole: Role,
    dto: CreateScoringEventDto,
  ) {
    // 1. Verify Match exists
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: {
        matchTeams: { include: { team: true } },
      },
    });

    if (!match) {
      throw new NotFoundException(`Match with ID '${matchId}' not found`);
    }

    // 2. Authorization check
    const isSystemUser = !scorerId || scorerId === 'system-organizer' || scorerId === 'system-user-id';
    if (
      !isSystemUser &&
      userRole !== Role.ADMIN &&
      userRole !== Role.ORGANIZER &&
      match.organizerId !== scorerId
    ) {
      throw new ForbiddenException('You do not have permission to score this match');
    }

    // 3. Idempotency Check
    if (dto.clientEventId) {
      const existing = await (this.prisma as any).matchEvent.findUnique({
        where: { clientEventId: dto.clientEventId },
      });
      if (existing) {
        this.logger.log(`Duplicate event detected via clientEventId: ${dto.clientEventId}`);
        return this.getLiveScorecard(matchId);
      }
    }

    // 4. Verify Player if provided
    let verifiedPlayerId: string | null = null;
    if (dto.playerId) {
      const playerProfile = await this.prisma.playerProfile.findFirst({
        where: {
          OR: [{ id: dto.playerId }, { userId: dto.playerId }],
        },
      });
      if (!playerProfile) {
        throw new NotFoundException(`Player with ID '${dto.playerId}' is not registered on Playxera`);
      }
      verifiedPlayerId = playerProfile.id;
    }

    // 5. Verify Secondary Player if provided
    let verifiedSecondaryPlayerId: string | null = null;
    if (dto.secondaryPlayerId) {
      const secProfile = await this.prisma.playerProfile.findFirst({
        where: {
          OR: [{ id: dto.secondaryPlayerId }, { userId: dto.secondaryPlayerId }],
        },
      });
      if (secProfile) verifiedSecondaryPlayerId = secProfile.id;
    }

    const gameType = dto.gameType || match.sportId || 'CRICKET';
    const strategy = this.getStrategy(gameType);

    // 6. Execute Atomic Database Transaction
    return this.prisma.$transaction(async (tx) => {
      // Calculate sequence number
      const prevEventsCount = await (tx as any).matchEvent.count({
        where: { matchId },
      });

      // Create MatchEvent
      const newEvent = await (tx as any).matchEvent.create({
        data: {
          matchId,
          gameType,
          teamId: dto.teamId,
          playerId: verifiedPlayerId,
          secondaryPlayerId: verifiedSecondaryPlayerId,
          scorerId: isSystemUser ? (match.organizerId || 'system-organizer') : scorerId,
          eventType: dto.eventType.toUpperCase(),
          eventValue: dto.eventValue || 0,
          period: dto.period || 'INNINGS_1',
          sequenceNumber: prevEventsCount + 1,
          metadata: dto.metadata || {},
          clientEventId: dto.clientEventId,
        },
      });

      // Fetch all active events for recalculation
      const allEvents = await (tx as any).matchEvent.findMany({
        where: { matchId, isReversed: false },
        orderBy: { sequenceNumber: 'asc' },
      });

      // Recalculate score via Strategy
      const scoreResult = strategy.calculateScore(allEvents);

      // Update Match Status to LIVE if it was UPCOMING
      await tx.match.update({
        where: { id: matchId },
        data: {
          status: 'LIVE',
        },
      });

      // Update MatchTeam Scores
      const homeTeam = (match as any).matchTeams[0];
      const awayTeam = (match as any).matchTeams[1];
      if (homeTeam) {
        await tx.matchTeam.update({
          where: { id: homeTeam.id },
          data: {
            score: `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`,
          },
        });
      }
      if (awayTeam) {
        await tx.matchTeam.update({
          where: { id: awayTeam.id },
          data: {
            score: `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`,
          },
        });
      }

      // Update Player Match & Career Statistics if player provided
      if (verifiedPlayerId && dto.teamId) {
        await this.updatePlayerStatisticsTx(
          tx,
          matchId,
          verifiedPlayerId,
          dto.teamId,
          dto.gameType || 'CRICKET',
          dto.eventType.toUpperCase(),
          dto.eventValue || 0,
          dto.metadata || {},
        );
      }

      // Upsert ScoreSnapshot
      const snapshot = await (tx as any).scoreSnapshot.upsert({
        where: { matchId },
        create: {
          matchId,
          homeScore: scoreResult.homeScore,
          awayScore: scoreResult.awayScore,
          homeWickets: scoreResult.homeWickets,
          awayWickets: scoreResult.awayWickets,
          homeOvers: scoreResult.homeOversText,
          awayOvers: scoreResult.awayOversText,
          homeScoreText: `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`,
          awayScoreText: `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`,
          period: scoreResult.periodText,
          statusText: scoreResult.statusText,
          stateData: scoreResult.stateData || {},
        },
        update: {
          homeScore: scoreResult.homeScore,
          awayScore: scoreResult.awayScore,
          homeWickets: scoreResult.homeWickets,
          awayWickets: scoreResult.awayWickets,
          homeOvers: scoreResult.homeOversText,
          awayOvers: scoreResult.awayOversText,
          homeScoreText: `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`,
          awayScoreText: `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`,
          period: scoreResult.periodText,
          statusText: scoreResult.statusText,
          stateData: scoreResult.stateData || {},
        },
      });

      const responsePayload = {
        success: true,
        eventId: newEvent.id,
        matchId,
        gameType,
        score: {
          homeScore: scoreResult.homeScore,
          awayScore: scoreResult.awayScore,
          homeWickets: scoreResult.homeWickets,
          awayWickets: scoreResult.awayWickets,
          homeOvers: scoreResult.homeOversText,
          awayOvers: scoreResult.awayOversText,
          statusText: scoreResult.statusText,
        },
        latestEvent: {
          id: newEvent.id,
          eventType: newEvent.eventType,
          eventValue: newEvent.eventValue,
          period: newEvent.period,
        },
        snapshot,
        timestamp: new Date().toISOString(),
      };

      // Broadcast live update via WebSockets
      this.scoringGateway.broadcastMatchScoreUpdated(matchId, responsePayload);

      return responsePayload;
    });
  }

  private async updatePlayerStatisticsTx(
    tx: any,
    matchId: string,
    playerId: string,
    teamId: string,
    gameType: string,
    eventType: string,
    eventValue: number,
    metadata: any,
  ) {
    const isCricket = gameType.toUpperCase().includes('CRICKET');
    const extraType = (metadata.extraType || '').toUpperCase();

    // 1. Upsert PlayerMatchStatistic
    const matchStat = await (tx as any).playerMatchStatistic.findUnique({
      where: { matchId_playerId: { matchId, playerId } },
    });

    let runs = matchStat?.runs || 0;
    let balls = matchStat?.balls || 0;
    let fours = matchStat?.fours || 0;
    let sixes = matchStat?.sixes || 0;
    let wickets = matchStat?.wickets || 0;
    let legalBalls = matchStat?.legalBalls || 0;
    let runsConceded = matchStat?.runsConceded || 0;
    let goals = matchStat?.goals || 0;

    if (eventType === 'RUN' || eventType === 'FOUR' || eventType === 'SIX') {
      runs += eventValue;
      if (extraType !== 'WIDE' && extraType !== 'NO_BALL') {
        balls += 1;
      }
      if (eventValue === 4) fours += 1;
      if (eventValue === 6) sixes += 1;
    } else if (eventType === 'WICKET') {
      wickets += 1;
    } else if (eventType === 'GOAL') {
      goals += 1;
    }

    const strikeRate = balls > 0 ? (runs / balls) * 100 : 0;
    const economyRate = legalBalls > 0 ? (runsConceded / (legalBalls / 6)) : 0;

    await (tx as any).playerMatchStatistic.upsert({
      where: { matchId_playerId: { matchId, playerId } },
      create: {
        matchId,
        playerId,
        teamId,
        gameType,
        runs,
        balls,
        fours,
        sixes,
        wickets,
        legalBalls,
        runsConceded,
        goals,
        strikeRate,
        economyRate,
      },
      update: {
        runs,
        balls,
        fours,
        sixes,
        wickets,
        legalBalls,
        runsConceded,
        goals,
        strikeRate,
        economyRate,
      },
    });

    // 2. Automatically update PlayerProfile Career Statistic (PlayerStatistic)
    const career = await tx.playerStatistic.findFirst({
      where: { playerId },
    });

    if (career) {
      await tx.playerStatistic.update({
        where: { id: career.id },
        data: {
          runs: career.runs + (eventType === 'RUN' || eventType === 'FOUR' || eventType === 'SIX' ? eventValue : 0),
          wickets: career.wickets + (eventType === 'WICKET' ? 1 : 0),
          goals: career.goals + (eventType === 'GOAL' ? 1 : 0),
        },
      });
    } else {
      await tx.playerStatistic.create({
        data: {
          playerId,
          runs: eventType === 'RUN' || eventType === 'FOUR' || eventType === 'SIX' ? eventValue : 0,
          wickets: eventType === 'WICKET' ? 1 : 0,
          goals: eventType === 'GOAL' ? 1 : 0,
        },
      });
    }
  }

  async undoScoringEvent(matchId: string, eventId: string, scorerId: string, userRole: Role) {
    const event = await (this.prisma as any).matchEvent.findUnique({
      where: { id: eventId },
    });

    if (!event || event.matchId !== matchId) {
      throw new NotFoundException(`Scoring event '${eventId}' not found for match '${matchId}'`);
    }

    if (event.isReversed) {
      throw new BadRequestException('Event has already been undone/reversed');
    }

    return this.prisma.$transaction(async (tx) => {
      // Mark event as reversed
      await (tx as any).matchEvent.update({
        where: { id: eventId },
        data: {
          isReversed: true,
          reversedAt: new Date(),
        },
      });

      // Recalculate remaining active events
      const allEvents = await (tx as any).matchEvent.findMany({
        where: { matchId, isReversed: false },
        orderBy: { sequenceNumber: 'asc' },
      });

      const strategy = this.getStrategy(event.gameType);
      const scoreResult = strategy.calculateScore(allEvents);

      // Update Snapshot
      const snapshot = await (tx as any).scoreSnapshot.upsert({
        where: { matchId },
        create: {
          matchId,
          homeScore: scoreResult.homeScore,
          awayScore: scoreResult.awayScore,
          homeWickets: scoreResult.homeWickets,
          awayWickets: scoreResult.awayWickets,
          homeOvers: scoreResult.homeOversText,
          awayOvers: scoreResult.awayOversText,
          homeScoreText: `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`,
          awayScoreText: `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`,
          period: scoreResult.periodText,
          statusText: scoreResult.statusText,
        },
        update: {
          homeScore: scoreResult.homeScore,
          awayScore: scoreResult.awayScore,
          homeWickets: scoreResult.homeWickets,
          awayWickets: scoreResult.awayWickets,
          homeOvers: scoreResult.homeOversText,
          awayOvers: scoreResult.awayOversText,
          homeScoreText: `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`,
          awayScoreText: `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`,
          period: scoreResult.periodText,
          statusText: scoreResult.statusText,
        },
      });

      const payload = {
        success: true,
        reversedEventId: eventId,
        matchId,
        score: scoreResult,
        snapshot,
        timestamp: new Date().toISOString(),
      };

      this.scoringGateway.broadcastMatchScoreUpdated(matchId, payload);
      return payload;
    });
  }

  async getLiveScorecard(matchId: string) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: {
        matchTeams: { include: { team: true } },
        matchPlayers: { include: { player: { include: { user: true } } } },
        // scoreSnapshot relation
      },
    });

    if (!match) {
      throw new NotFoundException(`Match with ID '${matchId}' not found`);
    }

    const events = await (this.prisma as any).matchEvent.findMany({
      where: { matchId, isReversed: false },
      orderBy: { sequenceNumber: 'asc' },
    });

    const strategy = this.getStrategy(match.sportId || 'CRICKET');
    const scoreResult = strategy.calculateScore(events, (match as any).scoreSnapshot);

    const playerStats = await (this.prisma as any).playerMatchStatistic.findMany({
      where: { matchId },
      include: { player: { include: { user: true } } },
    });

    return {
      matchId: match.id,
      title: match.title,
      status: match.status,
      sportId: match.sportId,
      teams: (match as any).matchTeams.map((mt: any) => ({
        id: mt.team.id,
        name: mt.team.name,
        logo: mt.team.logo,
        score: mt.score,
      })),
      score: {
        homeScore: scoreResult.homeScore,
        awayScore: scoreResult.awayScore,
        homeWickets: scoreResult.homeWickets,
        awayWickets: scoreResult.awayWickets,
        homeOvers: scoreResult.homeOversText,
        awayOvers: scoreResult.awayOversText,
        periodText: scoreResult.periodText,
        statusText: scoreResult.statusText,
      },
      players: (match as any).matchPlayers.map((mp: any) => ({
        id: mp.player.id,
        userId: mp.player.userId,
        name: mp.player.user.name,
        role: mp.role,
        teamId: mp.teamId,
      })),
      playerStats,
      recentEvents: events.slice(-10).reverse(),
      snapshot: (match as any).scoreSnapshot,
    };
  }

  async getMatchEvents(matchId: string) {
    return (this.prisma as any).matchEvent.findMany({
      where: { matchId },
      orderBy: { sequenceNumber: 'asc' },
      include: {
        player: { include: { user: true } },
        team: true,
      },
    });
  }

  async getMatchPlayers(matchId: string) {
    return this.prisma.matchPlayer.findMany({
      where: { matchId },
      include: {
        player: { include: { user: true } },
        team: true,
      },
    });
  }

  async getPlayerMatchStatistics(playerId: string) {
    return (this.prisma as any).playerMatchStatistic.findMany({
      where: {
        OR: [{ playerId }, { player: { userId: playerId } }],
      },
      include: {
        match: true,
        team: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async getPlayerCareerStatistics(playerId: string) {
    const career = await this.prisma.playerStatistic.findFirst({
      where: {
        OR: [{ playerId }, { player: { userId: playerId } }],
      },
      include: {
        player: { include: { user: true } },
      },
    });

    const matchStats = await (this.prisma as any).playerMatchStatistic.findMany({
      where: {
        OR: [{ playerId }, { player: { userId: playerId } }],
      },
    });

    let totalRuns = 0;
    let totalWickets = 0;
    let totalMatches = matchStats.length;

    for (const stat of matchStats) {
      totalRuns += stat.runs;
      totalWickets += stat.wickets;
    }

    return {
      playerId,
      totalMatches,
      totalRuns: career ? Math.max(career.runs, totalRuns) : totalRuns,
      totalWickets: career ? Math.max(career.wickets, totalWickets) : totalWickets,
      career,
    };
  }
}
