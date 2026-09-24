import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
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

export interface ActivePlayerState {
  strikerId?: string;
  nonStrikerId?: string;
  bowlerId?: string;
  innings?: string;
}

@Injectable()
export class ScoringService {
  private readonly logger = new Logger(ScoringService.name);
  private readonly cricketStrategy = new CricketScoringStrategy();
  private readonly footballStrategy = new FootballScoringStrategy();
  private readonly defaultStrategy = new DefaultSportsScoringStrategy();

  // In-memory stores
  private readonly matchEventsStore = new Map<string, any[]>();
  private readonly activePlayerStateStore = new Map<string, ActivePlayerState>();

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

  // Part 18: Player Validation - Verify player exists and belongs to MatchPlayer & Team
  private async validateAndRegisterMatchPlayer(matchId: string, playerId: string, teamId?: string) {
    if (!playerId) return null;

    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { id: playerId },
      include: { user: true },
    });

    if (!playerProfile) {
      const user = await this.prisma.user.findUnique({ where: { id: playerId } });
      if (user) {
        playerProfile = await this.prisma.playerProfile.findUnique({
          where: { userId: user.id },
          include: { user: true },
        });
      }
    }

    if (!playerProfile) {
      this.logger.warn(`Player profile not found for ID '${playerId}'`);
      return null;
    }

    const actualPlayerId = playerProfile.id;

    // Check MatchPlayer record
    let matchPlayer = await this.prisma.matchPlayer.findFirst({
      where: { matchId, playerId: actualPlayerId },
    });

    if (!matchPlayer && teamId) {
      matchPlayer = await this.prisma.matchPlayer.create({
        data: {
          matchId,
          playerId: actualPlayerId,
          teamId,
          role: 'PLAYER',
          selectionStatus: 'SELECTED',
        },
      }).catch(() => null);
    }

    return {
      playerProfile,
      matchPlayer,
    };
  }

  async createScoringEvent(
    matchId: string,
    scorerId: string,
    userRole: Role,
    dto: CreateScoringEventDto,
  ) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: {
        matchTeams: { include: { team: true } },
      },
    });

    if (!match) {
      throw new NotFoundException(`Match with ID '${matchId}' not found`);
    }

    const meta = dto.metadata || {};
    const strikerId = meta.strikerId || dto.playerId;
    const nonStrikerId = meta.nonStrikerId || dto.secondaryPlayerId;
    const bowlerId = meta.bowlerId;

    // Part 18: Validate Player & Team assignments
    if (strikerId) {
      await this.validateAndRegisterMatchPlayer(matchId, strikerId, dto.teamId);
    }
    if (nonStrikerId) {
      await this.validateAndRegisterMatchPlayer(matchId, nonStrikerId, dto.teamId);
    }
    if (bowlerId) {
      const bowlingTeamId = match.matchTeams.find((mt) => mt.teamId !== dto.teamId)?.teamId || dto.teamId;
      await this.validateAndRegisterMatchPlayer(matchId, bowlerId, bowlingTeamId);
    }

    // Part 19: Save Active Player State in snapshot store
    const currentState = this.activePlayerStateStore.get(matchId) || {};
    this.activePlayerStateStore.set(matchId, {
      strikerId: strikerId || currentState.strikerId,
      nonStrikerId: nonStrikerId || currentState.nonStrikerId,
      bowlerId: bowlerId || currentState.bowlerId,
      innings: dto.period || currentState.innings || 'INNINGS_1',
    });

    const events = this.matchEventsStore.get(matchId) || [];

    // Idempotency check
    if (dto.clientEventId && events.some((e) => e.clientEventId === dto.clientEventId)) {
      return this.getLiveScorecard(matchId);
    }

    const newEvent = {
      id: `evt_${Date.now()}_${Math.random().toString(36).substr(2, 5)}`,
      matchId,
      gameType: dto.gameType || match.sportId || 'CRICKET',
      teamId: dto.teamId,
      playerId: strikerId || dto.playerId,
      secondaryPlayerId: nonStrikerId || dto.secondaryPlayerId,
      eventType: dto.eventType.toUpperCase(),
      eventValue: dto.eventValue || 0,
      period: dto.period || 'INNINGS_1',
      sequenceNumber: events.length + 1,
      metadata: {
        ...meta,
        strikerId: strikerId || currentState.strikerId,
        nonStrikerId: nonStrikerId || currentState.nonStrikerId,
        bowlerId: bowlerId || currentState.bowlerId,
      },
      clientEventId: dto.clientEventId,
      isReversed: false,
      createdAt: new Date().toISOString(),
    };

    events.push(newEvent);
    this.matchEventsStore.set(matchId, events);

    const gameType = dto.gameType || match.sportId || 'CRICKET';
    const strategy = this.getStrategy(gameType);
    const scoreResult = strategy.calculateScore(events.filter((e) => !e.isReversed));

    // Update match status & scores in database
    await this.prisma.match.update({
      where: { id: matchId },
      data: { status: 'LIVE' },
    }).catch(() => null);

    const homeTeam = match.matchTeams[0];
    const awayTeam = match.matchTeams[1];
    if (homeTeam) {
      await this.prisma.matchTeam.update({
        where: { id: homeTeam.id },
        data: {
          score: `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`,
        },
      }).catch(() => null);
    }
    if (awayTeam) {
      await this.prisma.matchTeam.update({
        where: { id: awayTeam.id },
        data: {
          score: `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`,
        },
      }).catch(() => null);
    }

    // Part 20: Recalculate Career Statistics from active events
    const activeEvents = events.filter((e) => !e.isReversed);
    if (strikerId) {
      const isRun = ['RUN', 'FOUR', 'SIX'].includes(dto.eventType.toUpperCase());
      const isWicket = dto.eventType.toUpperCase() === 'WICKET';
      const isGoal = dto.eventType.toUpperCase() === 'GOAL';

      await this.prisma.playerStatistic.upsert({
        where: { playerId_sportId: { playerId: strikerId, sportId: match.sportId } },
        create: {
          playerId: strikerId,
          sportId: match.sportId,
          runs: isRun ? (dto.eventValue || 0) : 0,
          wickets: isWicket ? 1 : 0,
          goals: isGoal ? 1 : 0,
        },
        update: {
          runs: isRun ? { increment: dto.eventValue || 0 } : undefined,
          wickets: isWicket ? { increment: 1 } : undefined,
          goals: isGoal ? { increment: 1 } : undefined,
        },
      }).catch(() => null);
    }

    const payload = {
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
      activeState: this.activePlayerStateStore.get(matchId),
      latestEvent: newEvent,
      timestamp: new Date().toISOString(),
    };

    this.scoringGateway.broadcastMatchScoreUpdated(matchId, payload);
    return payload;
  }

  // Part 20: Undo Scoring Event - Recalculate clean score from active events
  async undoScoringEvent(matchId: string, eventId: string, scorerId: string, userRole: Role) {
    const events = this.matchEventsStore.get(matchId) || [];
    const target = events.find((e) => e.id === eventId);
    if (target) {
      target.isReversed = true;
    } else if (events.length > 0) {
      events[events.length - 1].isReversed = true;
    }

    const activeEvents = events.filter((e) => !e.isReversed);
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: { matchTeams: true },
    });

    const strategy = this.getStrategy(match?.sportId || 'CRICKET');
    const scoreResult = strategy.calculateScore(activeEvents);

    if (match && match.matchTeams.length >= 2) {
      await this.prisma.matchTeam.update({
        where: { id: match.matchTeams[0].id },
        data: { score: `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})` },
      }).catch(() => null);
      await this.prisma.matchTeam.update({
        where: { id: match.matchTeams[1].id },
        data: { score: `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})` },
      }).catch(() => null);
    }

    const payload = {
      success: true,
      reversedEventId: eventId,
      matchId,
      score: scoreResult,
      activeState: this.activePlayerStateStore.get(matchId),
      timestamp: new Date().toISOString(),
    };

    this.scoringGateway.broadcastMatchScoreUpdated(matchId, payload);
    return payload;
  }

  // Part 21 & Part 22: Calculate Bowler & Batter stats from events
  async getLiveScorecard(matchId: string) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: {
        matchTeams: {
          include: {
            team: {
              include: {
                members: {
                  include: {
                    player: {
                      include: { user: true },
                    },
                  },
                },
              },
            },
          },
        },
        matchPlayers: {
          include: {
            player: { include: { user: true } },
          },
        },
      },
    });

    if (!match) {
      throw new NotFoundException(`Match with ID '${matchId}' not found`);
    }

    const events = (this.matchEventsStore.get(matchId) || []).filter((e) => !e.isReversed);
    const strategy = this.getStrategy(match.sportId || 'CRICKET');
    const scoreResult = strategy.calculateScore(events);

    // Build registered player list
    let playersList: any[] = [];
    if (match.matchPlayers && match.matchPlayers.length > 0) {
      playersList = match.matchPlayers.map((mp) => ({
        id: mp.player.id,
        userId: mp.player.userId,
        name: mp.player.user.name,
        role: mp.role || 'PLAYER',
        teamId: mp.teamId,
        code: `PX-IND-${mp.player.id.substring(0, 4).toUpperCase()}`,
      }));
    } else {
      for (const mt of match.matchTeams) {
        if (mt.team && mt.team.members && mt.team.members.length > 0) {
          for (const mem of mt.team.members) {
            playersList.push({
              id: mem.player.id,
              userId: mem.player.userId,
              name: mem.player.user.name,
              role: (mem.player as any).primaryPosition || 'PLAYER',
              teamId: mt.team.id,
              code: `PX-IND-${mem.player.id.substring(0, 4).toUpperCase()}`,
            });
          }
        }
      }
    }

    // Part 21: Compute live batter & bowler statistics from events
    const playerStatsMap = new Map<string, any>();
    playersList.forEach((p) => {
      playerStatsMap.set(p.id, {
        ...p,
        runs: 0,
        balls: 0,
        fours: 0,
        sixes: 0,
        strikeRate: 0,
        overs: '0.0',
        bowlerLegalBalls: 0,
        runsConceded: 0,
        wicketsTaken: 0,
        economy: 0,
      });
    });

    for (const evt of events) {
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue || 0;
      const meta = evt.metadata || {};
      const strikerId = meta.strikerId || evt.playerId;
      const bowlerId = meta.bowlerId;

      if (strikerId && playerStatsMap.has(strikerId)) {
        const p = playerStatsMap.get(strikerId);
        if (type === 'RUN' || type === 'SCORE') {
          p.runs += val;
          p.balls += 1;
        } else if (type === 'FOUR') {
          p.runs += 4;
          p.fours += 1;
          p.balls += 1;
        } else if (type === 'SIX') {
          p.runs += 6;
          p.sixes += 1;
          p.balls += 1;
        } else if (type === 'DOT' || type === 'FOUL') {
          p.balls += 1;
        } else if (type === 'WICKET') {
          p.balls += 1;
        }
        p.strikeRate = p.balls > 0 ? parseFloat(((p.runs / p.balls) * 100).toFixed(1)) : 0;
      }

      if (bowlerId && playerStatsMap.has(bowlerId)) {
        const b = playerStatsMap.get(bowlerId);
        const extraType = (meta.extraType || '').toUpperCase();
        const isLegal = extraType !== 'WIDE' && extraType !== 'NO_BALL';

        if (isLegal) {
          b.bowlerLegalBalls += 1;
        }

        if (type === 'RUN' || type === 'FOUR' || type === 'SIX') {
          b.runsConceded += val;
        } else if (extraType === 'WIDE' || extraType === 'NO_BALL') {
          b.runsConceded += 1 + val;
        } else if (type === 'WICKET') {
          b.wicketsTaken += 1;
        }

        const oversFloat = Math.floor(b.bowlerLegalBalls / 6) + (b.bowlerLegalBalls % 6) / 6;
        b.overs = `${Math.floor(b.bowlerLegalBalls / 6)}.${b.bowlerLegalBalls % 6}`;
        b.economy = oversFloat > 0 ? parseFloat((b.runsConceded / oversFloat).toFixed(2)) : 0;
      }
    }

    const activeState = this.activePlayerStateStore.get(matchId) || {};

    return {
      matchId: match.id,
      title: match.title,
      status: match.status,
      sportId: match.sportId,
      teams: match.matchTeams.map((mt: any) => ({
        id: mt.team ? mt.team.id : mt.teamId,
        name: mt.team ? mt.team.name : 'Team',
        logo: mt.team ? mt.team.logo : null,
        score: mt.score || '0/0 (0.0 ov)',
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
      activeState,
      players: Array.from(playerStatsMap.values()),
      playerStats: Array.from(playerStatsMap.values()),
      recentEvents: events.slice(-15).reverse(),
    };
  }

  async getMatchEvents(matchId: string) {
    return (this.matchEventsStore.get(matchId) || []).filter((e) => !e.isReversed);
  }
}
