import * as fs from 'fs';
import * as path from 'path';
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
import {
  SetBasedScoringStrategy,
  PeriodTeamGoalScoringStrategy,
  KabaddiScoringStrategy,
  CombatScoringStrategy,
  EsportsScoringStrategy,
  TargetFrameRaceScoringStrategy,
  TimedLowerWinsScoringStrategy,
  PrecisionRingScoringStrategy,
  GolfStrokePlayScoringStrategy,
  ChessMatchScoringStrategy,
  SnookerFrameScoringStrategy,
  JudgeAndMultiScoringStrategy,
} from './scoring-strategies/multi-sport-scoring.strategy';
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
  battingTeamId?: string;
  bowlingTeamId?: string;
  maxOvers?: number;
}

@Injectable()
export class ScoringService {
  private readonly logger = new Logger(ScoringService.name);
  private readonly cricketStrategy = new CricketScoringStrategy();
  private readonly footballStrategy = new FootballScoringStrategy();
  private readonly defaultStrategy = new DefaultSportsScoringStrategy();

  // Disk-backed in-memory stores
  private readonly matchEventsStore = new Map<string, any[]>();
  private readonly activePlayerStateStore = new Map<string, ActivePlayerState>();
  private readonly dataDir = path.join(process.cwd(), 'data');
  private readonly eventsFilePath = path.join(this.dataDir, 'match_events_store.json');
  private readonly activeStateFilePath = path.join(this.dataDir, 'active_player_state_store.json');

  constructor(
    private readonly prisma: PrismaService,
    private readonly scoringGateway: ScoringGateway,
  ) {
    this.loadDiskStores();
  }

  private loadDiskStores() {
    try {
      if (!fs.existsSync(this.dataDir)) {
        fs.mkdirSync(this.dataDir, { recursive: true });
      }
      if (fs.existsSync(this.eventsFilePath)) {
        const raw = fs.readFileSync(this.eventsFilePath, 'utf8');
        const obj = JSON.parse(raw);
        for (const [k, v] of Object.entries(obj)) {
          this.matchEventsStore.set(k, v as any[]);
        }
      }
      if (fs.existsSync(this.activeStateFilePath)) {
        const raw = fs.readFileSync(this.activeStateFilePath, 'utf8');
        const obj = JSON.parse(raw);
        for (const [k, v] of Object.entries(obj)) {
          this.activePlayerStateStore.set(k, v as ActivePlayerState);
        }
      }
    } catch (e) {
      this.logger.error(`Error loading disk stores: ${e.message}`);
    }
  }

  private saveEventsMap() {
    try {
      if (!fs.existsSync(this.dataDir)) fs.mkdirSync(this.dataDir, { recursive: true });
      const obj: Record<string, any[]> = {};
      this.matchEventsStore.forEach((v, k) => { obj[k] = v; });
      fs.writeFileSync(this.eventsFilePath, JSON.stringify(obj, null, 2), 'utf8');
    } catch (e) {
      this.logger.error(`Error saving events map to disk: ${e.message}`);
    }
  }

  private saveActiveStateMap() {
    try {
      if (!fs.existsSync(this.dataDir)) fs.mkdirSync(this.dataDir, { recursive: true });
      const obj: Record<string, ActivePlayerState> = {};
      this.activePlayerStateStore.forEach((v, k) => { obj[k] = v; });
      fs.writeFileSync(this.activeStateFilePath, JSON.stringify(obj, null, 2), 'utf8');
    } catch (e) {
      this.logger.error(`Error saving active state map to disk: ${e.message}`);
    }
  }

  private async ensureMatchEventsLoaded(matchId: string): Promise<any[]> {
    const cached = this.matchEventsStore.get(matchId);
    if (cached && cached.length > 0) return cached;
    if (this.prisma.matchScoringEvent?.findMany) {
      const dbEvents = await this.prisma.matchScoringEvent.findMany({
        where: { matchId },
        orderBy: { sequenceNumber: 'asc' },
      });
      if (dbEvents.length > 0) {
        const mapped = dbEvents.map((e) => ({
          ...e,
          createdAt: e.createdAt instanceof Date ? e.createdAt.toISOString() : e.createdAt,
        }));
        this.matchEventsStore.set(matchId, mapped);
        return mapped;
      }
    }
    return cached || [];
  }

  private async ensureActiveStateLoaded(matchId: string): Promise<ActivePlayerState | undefined> {
    const cached = this.activePlayerStateStore.get(matchId);
    if (cached) return cached;
    if (this.prisma.matchActivePlayerState?.findUnique) {
      const dbState = await this.prisma.matchActivePlayerState.findUnique({
        where: { matchId },
      });
      if (dbState) {
        const mapped: ActivePlayerState = {
          strikerId: dbState.strikerId || undefined,
          nonStrikerId: dbState.nonStrikerId || undefined,
          bowlerId: dbState.bowlerId || undefined,
          innings: dbState.innings || 'INNINGS_1',
          battingTeamId: dbState.battingTeamId || undefined,
          bowlingTeamId: dbState.bowlingTeamId || undefined,
          maxOvers: dbState.maxOvers ?? undefined,
        };
        this.activePlayerStateStore.set(matchId, mapped);
        return mapped;
      }
    }
    return undefined;
  }

  private getStrategy(gameType?: string): ISportScoringStrategy {
    const type = (gameType || '').toUpperCase().trim();
    if (type.includes('CRICKET')) return this.cricketStrategy;
    if (type.includes('FOOTBALL') || type.includes('SOCCER')) return this.footballStrategy;

    // Set/Game-based net & racket sports
    if (type.includes('VOLLEY')) return new SetBasedScoringStrategy('Volleyball', 'Set', 25, true);
    if (type.includes('BADMINTON')) return new SetBasedScoringStrategy('Badminton', 'Game', 21, true);
    if (type.includes('TABLE') || type.includes('PING')) return new SetBasedScoringStrategy('Table Tennis', 'Game', 11, true);
    if (type.includes('PICKLE')) return new SetBasedScoringStrategy('Pickleball', 'Game', 11, true);
    if (type.includes('SQUASH')) return new SetBasedScoringStrategy('Squash', 'Game', 11, true);
    if (type.includes('PADEL')) return new SetBasedScoringStrategy('Padel', 'Set', 6, true);
    if (type.includes('TENNIS')) return new SetBasedScoringStrategy('Tennis', 'Set', 6, true);

    // Period/Goal/Point team sports
    if (type.includes('HOCKEY')) return new PeriodTeamGoalScoringStrategy('Field Hockey', 'Q1', 'goal');
    if (type.includes('BASKET')) return new PeriodTeamGoalScoringStrategy('Basketball', 'Q1', 'pt');
    if (type.includes('HANDBALL')) return new PeriodTeamGoalScoringStrategy('Handball', '1st Half', 'goal');
    if (type.includes('RUGBY')) return new PeriodTeamGoalScoringStrategy('Rugby', '1st Half', 'pt');
    if (type.includes('KHO')) return new PeriodTeamGoalScoringStrategy('Kho-Kho', 'Inning 1', 'pt');

    // Kabaddi
    if (type.includes('KABADDI')) return new KabaddiScoringStrategy();

    // Combat sports
    if (type.includes('BOX')) return new CombatScoringStrategy('Boxing', 'Round 1');
    if (type.includes('WRESTL')) return new CombatScoringStrategy('Wrestling', 'Period 1');
    if (
      type.includes('MMA') ||
      type.includes('MARTIAL') ||
      type.includes('KARATE') ||
      type.includes('TAEKWONDO') ||
      type.includes('COMBAT')
    ) {
      return new CombatScoringStrategy('MMA / Martial Arts', 'Round 1');
    }

    // Esports & Gaming
    if (
      type.includes('ESPORT') ||
      type.includes('GAMING') ||
      type.includes('BGMI') ||
      type.includes('VALORANT') ||
      type.includes('FIFA')
    ) {
      return new EsportsScoringStrategy();
    }

    // Target, Frame, Race, Precision, & Judging sports
    if (type.includes('ARCHERY')) return new PrecisionRingScoringStrategy('Archery', 'End 1');
    if (type.includes('SHOOT')) return new PrecisionRingScoringStrategy('Shooting', 'Series 1');
    if (type.includes('GOLF')) return new GolfStrokePlayScoringStrategy();
    if (type.includes('SNOOKER') || type.includes('BILLIARD') || type.includes('POOL')) {
      return new SnookerFrameScoringStrategy();
    }
    if (type.includes('SWIM')) return new TimedLowerWinsScoringStrategy('Swimming', 'Heat');
    if (type.includes('ATHLETIC') || type.includes('TRACK')) {
      return new TimedLowerWinsScoringStrategy('Athletics & Track', 'Heat');
    }
    if (type.includes('CYCL')) return new TimedLowerWinsScoringStrategy('Cycling', 'Stage 1');
    if (type.includes('SKAT') || type.includes('ROLLER')) {
      return new TimedLowerWinsScoringStrategy('Skating', 'Heat');
    }
    if (type.includes('MOTOR') || type.includes('KART') || type.includes('RACE')) {
      return new TargetFrameRaceScoringStrategy('Motor Sport', 'Practice', 'pt');
    }
    if (type.includes('CHESS')) return new ChessMatchScoringStrategy();
    if (type.includes('GYMNAST')) {
      return new JudgeAndMultiScoringStrategy('Gymnastics', 'Rotation 1', 'GYMNASTICS');
    }
    if (type.includes('FITNESS') || type.includes('CROSSFIT')) {
      return new JudgeAndMultiScoringStrategy('Fitness & Crossfit', 'WOD 1', 'FITNESS');
    }
    if (type.includes('YOGA') || type.includes('WELLNESS')) {
      return new JudgeAndMultiScoringStrategy('Yoga & Wellness', 'Round 1', 'YOGA');
    }
    if (type.includes('MULTI')) {
      return new JudgeAndMultiScoringStrategy('Multi-Sport', 'Segment 1', 'MULTI');
    }

    return this.defaultStrategy;
  }

  public extractMaxOvers(match: any): number {
    if (!match) return 20;
    // 1. Check activePlayerStateStore for matchId
    const active = this.activePlayerStateStore.get(match.id);
    if (active && (active as any).maxOvers) {
      const ov = parseInt(String((active as any).maxOvers), 10);
      if (!isNaN(ov) && ov > 0) return ov;
    }
    // 2. Check match.description (e.g. "10", "10 overs", "T20", "20 ov")
    if (match.description) {
      const trimmed = match.description.trim();
      if (/^\d+$/.test(trimmed)) {
        const parsed = parseInt(trimmed, 10);
        if (parsed > 0 && parsed <= 100) return parsed;
      }
      const m = match.description.match(/(\d+)\s*(?:overs?|ov)\b/i) || match.description.match(/\bT(\d+)\b/i);
      if (m && m[1]) {
        const parsed = parseInt(m[1], 10);
        if (parsed > 0 && parsed <= 100) return parsed;
      }
    }
    // 3. Check tournament description (e.g. "10", "50")
    if (match.tournament?.description) {
      const trimmed = match.tournament.description.trim();
      if (/^\d+$/.test(trimmed)) {
        const parsed = parseInt(trimmed, 10);
        if (parsed > 0 && parsed <= 100) return parsed;
      }
      const m = match.tournament.description.match(/(\d+)\s*(?:overs?|ov)\b/i) || match.tournament.description.match(/\bT(\d+)\b/i);
      if (m && m[1]) {
        const parsed = parseInt(m[1], 10);
        if (parsed > 0 && parsed <= 100) return parsed;
      }
    }
    // 4. Default for cricket
    return 20;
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
        sport: true,
        matchTeams: {
          orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
          include: { team: true },
        },
      },
    });

    if (!match) {
      throw new NotFoundException(`Match with ID '${matchId}' not found`);
    }

    if (userRole !== Role.ADMIN && match.organizerId !== scorerId) {
      throw new ForbiddenException(
        'Only the match organizer or an admin can record live scoring events',
      );
    }

    const meta = dto.metadata || {};
    const strikerId = meta.strikerId || dto.playerId;
    const nonStrikerId = meta.nonStrikerId || dto.secondaryPlayerId;
    const bowlerId = meta.bowlerId;

    // Detect if scoring event is for away team
    const awayTeam = match.matchTeams[1];
    const isAway = meta.teamType === 'AWAY' || meta.isAway === true || (dto.teamId && awayTeam && (dto.teamId === awayTeam.teamId || dto.teamId === awayTeam.id));
    meta.teamType = isAway ? 'AWAY' : 'HOME';
    meta.isAway = isAway;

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
    const currentState = (await this.ensureActiveStateLoaded(matchId)) || {};
    let nextStrikerId = strikerId || currentState.strikerId;
    let nextNonStrikerId = nonStrikerId || currentState.nonStrikerId;
    let nextBowlerId = bowlerId || currentState.bowlerId;

    const evUpper = dto.eventType.toUpperCase();
    if (evUpper === 'WICKET') {
      const isStriker = meta.isStriker !== false;
      if (isStriker) {
        nextStrikerId = undefined;
      } else {
        nextNonStrikerId = undefined;
      }
    } else if (evUpper === 'BATTER_CHANGE') {
      if (meta.isStriker !== false) {
        nextStrikerId = meta.newBatterId || meta.strikerId || dto.playerId;
      } else {
        nextNonStrikerId = meta.newBatterId || meta.nonStrikerId || dto.playerId;
      }
    } else if (evUpper === 'BOWLER_CHANGE') {
      nextBowlerId = meta.newBowlerId || bowlerId || dto.playerId;
    }

    const updatedActiveState: ActivePlayerState = {
      strikerId: nextStrikerId,
      nonStrikerId: nextNonStrikerId,
      bowlerId: nextBowlerId,
      innings: dto.period || currentState.innings || 'INNINGS_1',
      battingTeamId: meta.battingTeamId || currentState.battingTeamId,
      bowlingTeamId: meta.bowlingTeamId || currentState.bowlingTeamId,
      maxOvers: currentState.maxOvers,
    };
    this.activePlayerStateStore.set(matchId, updatedActiveState);
    this.saveActiveStateMap();

    if (this.prisma.matchActivePlayerState?.upsert) {
      await this.prisma.matchActivePlayerState.upsert({
        where: { matchId },
        create: { matchId, ...updatedActiveState },
        update: { ...updatedActiveState },
      }).catch((err) => this.logger.warn(`Failed to persist active player state: ${err?.message}`));
    }

    const events = await this.ensureMatchEventsLoaded(matchId);

    // Idempotency check
    if (dto.clientEventId && events.some((e) => e.clientEventId === dto.clientEventId)) {
      return this.getLiveScorecard(matchId);
    }

    let gameType = dto.gameType || match.sport?.name || match.sportId || 'CRICKET';
    if (gameType.includes('-') && gameType.length > 20) {
      const foundSport = await this.prisma.sport.findUnique({ where: { id: gameType } }).catch(() => null);
      if (foundSport) gameType = foundSport.name;
      else gameType = 'CRICKET';
    }

    const homeTeamId = match.matchTeams[0]?.teamId;
    const awayTeamId = match.matchTeams[1]?.teamId;
    const maxOvers = this.extractMaxOvers(match);
    const maxLegalBalls = maxOvers * 6;
    const isCricket = gameType.toUpperCase().includes('CRICKET');

    // Over limit validation for cricket matches
    if (isCricket) {
      const strategy = this.getStrategy(gameType);
      const scoreBefore = strategy.calculateScore(events.filter((e) => !e.isReversed), {
        homeTeamName: match.matchTeams[0]?.team?.name || 'Home team',
        awayTeamName: match.matchTeams[1]?.team?.name || 'Away team',
        homeTeamId,
        awayTeamId,
        maxOvers,
      });

      const isAwayTarget = (dto.period || 'INNINGS_1').toUpperCase() === 'INNINGS_2' || meta.teamType === 'AWAY' || dto.teamId === awayTeamId;
      const currentLegalBalls = isAwayTarget ? (scoreBefore.stateData?.awayLegalBalls || 0) : (scoreBefore.stateData?.homeLegalBalls || 0);
      const isBallDelivery = ['RUN', 'FOUR', 'SIX', 'DOT', 'WICKET', 'EXTRA'].includes(dto.eventType.toUpperCase());

      if (currentLegalBalls >= maxLegalBalls && isBallDelivery) {
        return {
          success: false,
          message: `Over limit reached (${maxOvers} Overs)! Complete Over. Cannot add more balls for this innings.`,
          isOverComplete: true,
          oversCompleted: true,
          score: {
            homeScore: scoreBefore.homeScore,
            awayScore: scoreBefore.awayScore,
            homeWickets: scoreBefore.homeWickets,
            awayWickets: scoreBefore.awayWickets,
            homeOvers: scoreBefore.homeOversText,
            awayOvers: scoreBefore.awayOversText,
            statusText: isAwayTarget ? `Complete Over - Match Finished` : `Complete Over • 1st Innings Completed (${maxOvers} Ov)`,
            periodText: scoreBefore.periodText,
            maxOvers,
            isOverComplete: true,
            isInningsComplete: scoreBefore.isInningsComplete,
            isMatchComplete: scoreBefore.isMatchComplete,
          },
          maxOvers,
          activeState: this.activePlayerStateStore.get(matchId),
        };
      }
    }

    const newEvent = {
      id: `evt_${Date.now()}_${Math.random().toString(36).substr(2, 5)}`,
      matchId,
      gameType,
      teamId: dto.teamId,
      playerId: strikerId || dto.playerId,
      secondaryPlayerId: nonStrikerId || dto.secondaryPlayerId,
      eventType: dto.eventType.toUpperCase(),
      eventValue: dto.eventValue || 0,
      period: dto.period || 'INNINGS_1',
      sequenceNumber: events.length + 1,
      metadata: {
        ...meta,
        strikerId: nextStrikerId,
        nonStrikerId: nextNonStrikerId,
        bowlerId: nextBowlerId,
      },
      clientEventId: dto.clientEventId,
      isReversed: false,
      createdAt: new Date().toISOString(),
    };

    events.push(newEvent);
    this.matchEventsStore.set(matchId, events);
    this.saveEventsMap();

    if (this.prisma.matchScoringEvent?.create) {
      try {
        await this.prisma.matchScoringEvent.create({
          data: {
            id: newEvent.id,
            matchId,
            gameType: newEvent.gameType,
            teamId: newEvent.teamId,
            playerId: newEvent.playerId,
            secondaryPlayerId: newEvent.secondaryPlayerId,
            eventType: newEvent.eventType,
            eventValue: newEvent.eventValue,
            period: newEvent.period,
            sequenceNumber: newEvent.sequenceNumber,
            metadata: newEvent.metadata,
            clientEventId: newEvent.clientEventId || null,
            isReversed: false,
          },
        });
      } catch (err: any) {
        if (err?.code === 'P2002') {
          if (dto.clientEventId) {
            this.matchEventsStore.delete(matchId);
            return this.getLiveScorecard(matchId);
          }
          const latest = await this.prisma.matchScoringEvent.findFirst({
            where: { matchId },
            orderBy: { sequenceNumber: 'desc' },
            select: { sequenceNumber: true },
          });
          newEvent.sequenceNumber = (latest?.sequenceNumber ?? newEvent.sequenceNumber) + 1;
          await this.prisma.matchScoringEvent.create({
            data: {
              id: newEvent.id,
              matchId,
              gameType: newEvent.gameType,
              teamId: newEvent.teamId,
              playerId: newEvent.playerId,
              secondaryPlayerId: newEvent.secondaryPlayerId,
              eventType: newEvent.eventType,
              eventValue: newEvent.eventValue,
              period: newEvent.period,
              sequenceNumber: newEvent.sequenceNumber,
              metadata: newEvent.metadata,
              clientEventId: newEvent.clientEventId || null,
              isReversed: false,
            },
          });
        } else {
          this.logger.error(`Failed to persist scoring event to DB: ${err?.message}`);
          throw err;
        }
      }
    }

    const strategy = this.getStrategy(gameType);
    const homeTeamName = match.matchTeams[0]?.team?.name || 'Home team';
    const awayTeamName = match.matchTeams[1]?.team?.name || 'Away team';
    const scoreResult = strategy.calculateScore(events.filter((e) => !e.isReversed), {
      homeTeamName,
      awayTeamName,
      homeTeamId,
      awayTeamId,
      maxOvers,
    });

    // Update match status & scores in database
    await this.prisma.match.update({
      where: { id: matchId },
      data: { status: 'LIVE' },
    }).catch(() => null);

    const homeTeam = match.matchTeams[0];

    if (homeTeam) {
      await this.prisma.matchTeam.update({
        where: { id: homeTeam.id },
        data: {
          score: isCricket
            ? `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`
            : `${scoreResult.homeScore}`,
        },
      }).catch(() => null);
    }
    if (awayTeam) {
      await this.prisma.matchTeam.update({
        where: { id: awayTeam.id },
        data: {
          score: isCricket
            ? `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`
            : `${scoreResult.awayScore}`,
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
        periodText: scoreResult.periodText,
        maxOvers: scoreResult.maxOvers || maxOvers,
        isOverComplete: scoreResult.isOverComplete,
        isInningsComplete: scoreResult.isInningsComplete,
        isMatchComplete: scoreResult.isMatchComplete,
      },
      maxOvers: scoreResult.maxOvers || maxOvers,
      isOverComplete: scoreResult.isOverComplete,
      activeState: this.activePlayerStateStore.get(matchId),
      latestEvent: newEvent,
      timestamp: new Date().toISOString(),
    };

    this.scoringGateway.broadcastMatchScoreUpdated(matchId, payload);
    return payload;
  }

  // Part 20: Undo Scoring Event - Recalculate clean score from active events
  async undoScoringEvent(matchId: string, eventId: string, scorerId: string, userRole: Role) {
    const accessMatch = await this.prisma.match.findUnique({
      where: { id: matchId },
      select: { organizerId: true },
    });
    if (!accessMatch) throw new NotFoundException('Match not found');
    if (userRole !== Role.ADMIN && accessMatch.organizerId !== scorerId) {
      throw new ForbiddenException('Only the match organizer or admin can undo scoring events');
    }

    const events = await this.ensureMatchEventsLoaded(matchId);
    const target = events.find((e) => e.id === eventId);
    if (!target) throw new NotFoundException('Scoring event not found');
    target.isReversed = true;
    this.saveEventsMap();

    if (this.prisma.matchScoringEvent?.updateMany) {
      await this.prisma.matchScoringEvent.updateMany({
        where: { id: eventId, matchId },
        data: { isReversed: true },
      }).catch((err) => this.logger.warn(`Failed to persist undo event to DB: ${err?.message}`));
    }

    const activeEvents = events.filter((e) => !e.isReversed);
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: {
        sport: true,
        matchTeams: {
          orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
          include: { team: true },
        },
      },
    });

    let sportName = match?.sport?.name || match?.sportId || 'CRICKET';
    if (sportName.includes('-') && sportName.length > 20) {
      const foundSport = await this.prisma.sport.findUnique({ where: { id: sportName } }).catch(() => null);
      if (foundSport) sportName = foundSport.name;
      else sportName = 'CRICKET';
    }

    const strategy = this.getStrategy(sportName);
    const homeTeamName = match?.matchTeams[0]?.team?.name || 'Home team';
    const awayTeamName = match?.matchTeams[1]?.team?.name || 'Away team';
    const scoreResult = strategy.calculateScore(activeEvents, { homeTeamName, awayTeamName });
    const isCricket = sportName.toUpperCase().includes('CRICKET');

    if (match && match.matchTeams.length >= 2) {
      await this.prisma.matchTeam.update({
        where: { id: match.matchTeams[0].id },
        data: {
          score: isCricket
            ? `${scoreResult.homeScore}/${scoreResult.homeWickets} (${scoreResult.homeOversText})`
            : `${scoreResult.homeScore}`,
        },
      }).catch(() => null);
      await this.prisma.matchTeam.update({
        where: { id: match.matchTeams[1].id },
        data: {
          score: isCricket
            ? `${scoreResult.awayScore}/${scoreResult.awayWickets} (${scoreResult.awayOversText})`
            : `${scoreResult.awayScore}`,
        },
      }).catch(() => null);
    }

    const payload = {
      success: true,
      reversedEventId: eventId,
      matchId,
      score: scoreResult,
      activeState: await this.ensureActiveStateLoaded(matchId),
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
        sport: true,
        tournament: {
          include: {
            registrations: {
              include: { team: true },
            },
          },
        },
        matchTeams: {
          orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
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

    let sportName = match.sport?.name || match.sportId || 'Cricket';
    if (sportName.includes('-') && sportName.length > 20) {
      const foundSport = await this.prisma.sport.findUnique({ where: { id: sportName } }).catch(() => null);
      if (foundSport) sportName = foundSport.name;
      else sportName = 'Cricket';
    }

    const homeTeamName = match.matchTeams[0]?.team?.name || 'Home team';
    const awayTeamName = match.matchTeams[1]?.team?.name || 'Away team';
    const homeTeamId = match.matchTeams[0]?.teamId;
    const awayTeamId = match.matchTeams[1]?.teamId;
    await this.ensureActiveStateLoaded(matchId);
    const maxOvers = this.extractMaxOvers(match);
    const allEvents = await this.ensureMatchEventsLoaded(matchId);
    const events = allEvents.filter((e) => !e.isReversed);
    const strategy = this.getStrategy(sportName);
    let scoreResult = strategy.calculateScore(events, {
      homeTeamName,
      awayTeamName,
      homeTeamId,
      awayTeamId,
      maxOvers,
    });

    // Fallback: If in-memory events store is empty, retrieve score from MatchTeam database records
    if (events.length === 0 && match.matchTeams.length >= 1) {
      const mt0 = match.matchTeams[0];
      const mt1 = match.matchTeams[1];
      if (mt0?.score || mt1?.score) {
        const parseScoreStr = (str?: string | null) => {
          if (!str) return { score: 0, wickets: 0, overs: '0.0' };
          const m = str.match(/^(\d+)(?:\/(\d+))?\s*(?:\(([\d.]+)\))?/);
          if (!m) return { score: parseInt(str, 10) || 0, wickets: 0, overs: '0.0' };
          return {
            score: parseInt(m[1], 10) || 0,
            wickets: parseInt(m[2], 10) || 0,
            overs: m[3] || '0.0',
          };
        };
        const p0 = parseScoreStr(mt0?.score);
        const p1 = parseScoreStr(mt1?.score);

        let statusText = scoreResult.statusText;
        if (p1.score > 0 || p1.wickets > 0 || p1.overs !== '0.0') {
          const target = p0.score + 1;
          const runsNeeded = target - p1.score;
          if (p1.score >= target) {
            const wRem = 10 - p1.wickets;
            statusText = `${awayTeamName} won by ${wRem} wicket${wRem === 1 ? '' : 's'}`;
          } else if (p1.wickets >= 10) {
            const margin = p0.score - p1.score;
            if (margin > 0) statusText = `${homeTeamName} won by ${margin} run${margin === 1 ? '' : 's'}`;
            else if (margin === 0) statusText = `Match Tied!`;
          } else if (runsNeeded > 0) {
            statusText = `${awayTeamName} need ${runsNeeded} run${runsNeeded === 1 ? '' : 's'} to win`;
          }
        }

        scoreResult = {
          homeScore: p0.score,
          awayScore: p1.score,
          homeWickets: p0.wickets,
          awayWickets: p1.wickets,
          homeOversText: p0.overs,
          awayOversText: p1.overs,
          periodText: scoreResult.periodText,
          statusText,
          maxOvers,
          isOverComplete: p0.overs.startsWith(`${maxOvers}.`) || p1.overs.startsWith(`${maxOvers}.`),
        };
      }
    }

    // Build comprehensive registered player list across matchPlayers, team.members, and tournament registrations
    const playersMap = new Map<string, any>();

    // 1. From matchPlayers
    for (const mp of match.matchPlayers || []) {
      if (mp.player?.id) {
        const avatar = (mp.player as any).profileImage || '';
        playersMap.set(mp.player.id, {
          id: mp.player.id,
          userId: mp.player.userId,
          name: mp.player.user?.name || 'Player',
          role: mp.role || (mp.player as any).primaryPosition || 'PLAYER',
          teamId: mp.teamId,
          avatar,
          profileImage: avatar,
          code: `PX-IND-${mp.player.id.substring(0, 4).toUpperCase()}`,
        });
      }
    }

    // 2. From team members in matchTeams
    for (const mt of match.matchTeams || []) {
      for (const mem of mt.team?.members || []) {
        if (mem.player?.id && !playersMap.has(mem.player.id)) {
          const avatar = (mem.player as any).profileImage || '';
          playersMap.set(mem.player.id, {
            id: mem.player.id,
            userId: mem.player.userId,
            name: mem.player.user?.name || 'Player',
            role: (mem.player as any).primaryPosition || 'PLAYER',
            teamId: mt.team.id,
            avatar,
            profileImage: avatar,
            code: `PX-IND-${mem.player.id.substring(0, 4).toUpperCase()}`,
          });
        }
      }
    }

    // 3. From tournament registrations rosterDetails
    if (match.tournament && match.tournament.registrations) {
      for (const reg of match.tournament.registrations) {
        const teamInMatch = match.matchTeams.find((mt) => mt.teamId === reg.teamId);
        if (teamInMatch && Array.isArray(reg.rosterDetails)) {
          for (const rPlayer of (reg.rosterDetails as any[])) {
            const pName = rPlayer?.name;
            const exists = Array.from(playersMap.values()).some(
              (p) => p.name.toLowerCase() === (pName || '').toLowerCase() && p.teamId === reg.teamId,
            );
            if (!exists && pName) {
              const idToUse = rPlayer.userId || `p_${reg.teamId}_${pName.replace(/\s+/g, '_')}`;
              const avatar = rPlayer.profileImage || rPlayer.avatar || rPlayer.photoUrl || '';
              playersMap.set(idToUse, {
                id: idToUse,
                userId: rPlayer.userId || idToUse,
                name: pName,
                role: rPlayer.role || 'PLAYER',
                teamId: reg.teamId,
                avatar,
                profileImage: avatar,
                code: rPlayer.playerCode || `PX-IND-${idToUse.substring(0, 4).toUpperCase()}`,
              });
            }
          }
        }
      }
    }

    const playersList = Array.from(playersMap.values());

    // Part 21 & Part 22: Compute live statistics for every sport
    const playerStatsMap = new Map<string, any>();
    playersList.forEach((p) => {
      playerStatsMap.set(p.id, {
        ...p,
        // Cricket Stats
        runs: 0,
        balls: 0,
        fours: 0,
        sixes: 0,
        strikeRate: 0,
        isOut: false,
        dismissalText: 'not out',
        overs: '0.0',
        bowlerLegalBalls: 0,
        runsConceded: 0,
        wicketsTaken: 0,
        economy: 0,

        // Football Stats
        goals: 0,
        assists: 0,
        yellowCards: 0,
        redCards: 0,
        ownGoals: 0,

        // Basketball Stats
        points: 0,
        threePointers: 0,
        freeThrows: 0,
        fouls: 0,

        // Kabaddi Stats
        touchPoints: 0,
        bonusPoints: 0,
        raidPoints: 0,
        tacklePoints: 0,
        superRaids: 0,

        // General Stats
        score: 0,
      });
    });

    // Helper to find player by ID, userId, or name
    const getPlayer = (idOrName?: string) => {
      if (!idOrName) return null;
      if (playerStatsMap.has(idOrName)) return playerStatsMap.get(idOrName);
      const lower = idOrName.toLowerCase().trim();
      for (const p of playerStatsMap.values()) {
        if (p.id === idOrName || p.userId === idOrName || p.name?.toLowerCase().trim() === lower) {
          return p;
        }
      }
      return null;
    };

    const isCricketSport = sportName.toLowerCase().includes('cricket');

    for (const evt of events) {
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue || 0;
      const meta = evt.metadata || {};
      const striker = isCricketSport ? getPlayer(meta.strikerId || evt.playerId) : null;
      const bowler = isCricketSport ? getPlayer(meta.bowlerId) : null;
      const extraType = (meta.extraType || '').toUpperCase();

      // 1. Cricket Batsman Stats
      if (striker) {
        const isLegalBatterBall = extraType !== 'WIDE';
        if (type === 'RUN' || type === 'SCORE') {
          striker.runs += val;
          if (isLegalBatterBall) striker.balls += 1;
          striker.score += val;
          striker.points += val;
        } else if (type === 'FOUR') {
          striker.runs += 4;
          striker.fours += 1;
          if (isLegalBatterBall) striker.balls += 1;
          striker.score += 4;
          striker.points += 4;
        } else if (type === 'SIX') {
          striker.runs += 6;
          striker.sixes += 1;
          if (isLegalBatterBall) striker.balls += 1;
          striker.score += 6;
          striker.points += 6;
        } else if (type === 'DOT') {
          if (isLegalBatterBall) striker.balls += 1;
        }
        striker.strikeRate = striker.balls > 0 ? parseFloat(((striker.runs / striker.balls) * 100).toFixed(1)) : 0;
      }

      // 2. Cricket Wickets & Dismissal Attribution
      if (type === 'WICKET') {
        const nonStriker = getPlayer(meta.nonStrikerId || evt.secondaryPlayerId);
        const dismissedBatter = getPlayer(meta.dismissedBatterId) ||
          getPlayer(meta.dismissedBatter) ||
          (meta.isStriker === false ? nonStriker : striker);

        if (dismissedBatter) {
          dismissedBatter.isOut = true;
          dismissedBatter.balls += 1;
          const wType = meta.wicketType || 'Out';
          const fielder = meta.fielder;
          const bowlerName = bowler?.name || meta.bowler;
          if (wType === 'Bowled') {
            dismissedBatter.dismissalText = bowlerName ? `b ${bowlerName}` : 'bowled';
          } else if (wType === 'Caught') {
            dismissedBatter.dismissalText = fielder && bowlerName ? `c ${fielder} b ${bowlerName}` : bowlerName ? `c & b ${bowlerName}` : 'caught';
          } else if (wType === 'Run Out') {
            dismissedBatter.dismissalText = fielder ? `run out (${fielder})` : 'run out';
          } else if (wType === 'LBW') {
            dismissedBatter.dismissalText = bowlerName ? `lbw b ${bowlerName}` : 'lbw';
          } else if (wType === 'Stumped') {
            dismissedBatter.dismissalText = fielder && bowlerName ? `st ${fielder} b ${bowlerName}` : 'stumped';
          } else {
            dismissedBatter.dismissalText = wType;
          }
        }
        if (bowler && meta.wicketType !== 'Run Out') {
          bowler.wicketsTaken += 1;
        }
      }

      // 3. Cricket Bowler Stats
      if (bowler) {
        const isDeliveryType =
          type === 'RUN' ||
          type === 'FOUR' ||
          type === 'SIX' ||
          type === 'DOT' ||
          type === 'SCORE' ||
          type === 'BYE' ||
          type === 'LEG_BYE' ||
          type === 'WICKET' ||
          type === 'EXTRA';
        const isLegal = isDeliveryType && extraType !== 'WIDE' && extraType !== 'NO_BALL';
        if (isLegal) {
          bowler.bowlerLegalBalls += 1;
        }
        if (type === 'RUN' || type === 'FOUR' || type === 'SIX') {
          bowler.runsConceded += val;
        } else if (extraType === 'WIDE' || extraType === 'NO_BALL') {
          bowler.runsConceded += 1 + val;
        } else if (type === 'DEDUCT_RUN') {
          const ded = val < 0 ? Math.abs(val) : (val || 1);
          bowler.runsConceded = Math.max(0, bowler.runsConceded - ded);
        } else if (type === 'DEDUCT_WICKET') {
          bowler.wicketsTaken = Math.max(0, bowler.wicketsTaken - 1);
        }
        const oversFloat = Math.floor(bowler.bowlerLegalBalls / 6) + (bowler.bowlerLegalBalls % 6) / 6;
        bowler.overs = `${Math.floor(bowler.bowlerLegalBalls / 6)}.${bowler.bowlerLegalBalls % 6}`;
        bowler.economy = oversFloat > 0 ? parseFloat((bowler.runsConceded / oversFloat).toFixed(2)) : 0;
      }

      // 4. Football / Basketball / Kabaddi / Multi-Sport Player Event Attribution
      const activePlayer = !isCricketSport
        ? getPlayer(evt.playerId || meta.playerId)
        : null;
      if (activePlayer) {
        if (type === 'SCORE' || type === 'RUN') {
          const inc = val || 1;
          activePlayer.points += inc;
          activePlayer.score += inc;
        }
        // Football
        if (type === 'GOAL' || type === 'PENALTY') {
          activePlayer.goals += 1;
          activePlayer.points += 1;
          activePlayer.score += 1;
        } else if (type === 'OWN_GOAL') {
          activePlayer.ownGoals += 1;
        } else if (type === 'YELLOW_CARD') {
          activePlayer.yellowCards += 1;
        } else if (type === 'RED_CARD') {
          activePlayer.redCards += 1;
        }

        // Basketball & Hockey
        if (type === 'POINT_1' || type === 'FREE_THROW') {
          activePlayer.points += 1;
          activePlayer.freeThrows += 1;
          activePlayer.score += 1;
        } else if (type === 'POINT_2') {
          activePlayer.points += 2;
          activePlayer.score += 2;
        } else if (type === 'FIELD_GOAL') {
          const fgInc = val > 0 ? val : 1;
          activePlayer.points += fgInc;
          activePlayer.score += fgInc;
          if (!sportName.toLowerCase().includes('basket')) {
            activePlayer.goals += 1;
          }
        } else if (type === 'POINT_3' || type === 'THREE_POINTER') {
          activePlayer.points += 3;
          activePlayer.threePointers += 1;
          activePlayer.score += 3;
        } else if (type === 'FOUL') {
          activePlayer.fouls += 1;
        }

        // Kabaddi
        if (type === 'TOUCH' || type === 'RAID') {
          activePlayer.touchPoints += val || 1;
          activePlayer.raidPoints += val || 1;
          activePlayer.points += val || 1;
          activePlayer.score += val || 1;
        } else if (type === 'BONUS') {
          activePlayer.bonusPoints += 1;
          activePlayer.raidPoints += 1;
          activePlayer.points += 1;
          activePlayer.score += 1;
        } else if (type === 'TACKLE') {
          activePlayer.tacklePoints += val || 1;
          activePlayer.points += val || 1;
          activePlayer.score += val || 1;
        } else if (type === 'SUPER_RAID') {
          activePlayer.touchPoints += 3;
          activePlayer.raidPoints += 3;
          activePlayer.points += 3;
          activePlayer.score += 3;
        } else if (type === 'SUPER_TACKLE') {
          activePlayer.tacklePoints += 2;
          activePlayer.points += 2;
          activePlayer.score += 2;
        }

        // Volleyball / Badminton / Tennis / Table Tennis / Hockey / Combat / Esports / General points
        if (
          type === 'POINT' ||
          type === 'ACE' ||
          type === 'SMASH' ||
          type === 'SPIKE' ||
          type === 'SPIKE_KILL' ||
          type === 'BLOCK' ||
          type === 'BLOCK_POINT' ||
          type === 'EDGE_BALL' ||
          type === 'WINNER' ||
          type === 'DROP' ||
          type === 'SERVICE_WINNER' ||
          type === 'SET_WON' ||
          type === 'GAME_WON' ||
          type === 'MAP_WON' ||
          type === 'ROUND_WON' ||
          type === 'PENALTY_CORNER_GOAL' ||
          type === 'PENALTY_STROKE' ||
          type === 'SHOOTOUT_GOAL' ||
          type === 'STRIKE' ||
          type === 'KICK_STRIKE' ||
          type === 'TAKEDOWN' ||
          type === 'KNOCKDOWN' ||
          type === 'KILL_FRAG' ||
          type === 'PLACEMENT_POINT' ||
          type === 'OBJECTIVE' ||
          type === 'TRY' ||
          type === 'BASKET'
        ) {
          const inc = val || 1;
          activePlayer.points += inc;
          activePlayer.score += inc;
          if (
            type === 'PENALTY_CORNER_GOAL' ||
            type === 'PENALTY_STROKE' ||
            type === 'SHOOTOUT_GOAL'
          ) {
            activePlayer.goals += 1;
          }
        } else if (type === 'DEDUCT' || type === 'POINT_MINUS') {
          const dec = Math.abs(val || 1);
          activePlayer.points = Math.max(0, activePlayer.points - dec);
          activePlayer.score = Math.max(0, activePlayer.score - dec);
        }
      }
    }

    const activeState = (await this.ensureActiveStateLoaded(matchId)) || {};

    const isCompleted = match.status === 'COMPLETED';
    let finalStatusText = scoreResult.statusText;
    if (isCompleted && !finalStatusText.toLowerCase().includes('completed') && !finalStatusText.toLowerCase().includes('won') && !finalStatusText.toLowerCase().includes('tied')) {
      finalStatusText = `MATCH COMPLETED • ${finalStatusText}`;
    }

    return {
      matchId: match.id,
      tournamentId: match.tournamentId || null,
      title: match.title,
      status: match.status,
      isCompleted,
      sportId: match.sportId,
      sportName,
      sport: match.sport || { id: match.sportId, name: sportName },
      teams: match.matchTeams.map((mt: any) => ({
        id: mt.team ? mt.team.id : mt.teamId,
        name: mt.team ? mt.team.name : 'Team',
        logo: mt.team ? mt.team.logo : null,
        score: mt.score || '0',
      })),
      score: {
        homeScore: scoreResult.homeScore,
        awayScore: scoreResult.awayScore,
        homeWickets: scoreResult.homeWickets,
        awayWickets: scoreResult.awayWickets,
        homeOvers: scoreResult.homeOversText,
        awayOvers: scoreResult.awayOversText,
        periodText: isCompleted ? 'FINISHED' : scoreResult.periodText,
        statusText: finalStatusText,
        maxOvers: scoreResult.maxOvers || maxOvers,
        isOverComplete: scoreResult.isOverComplete,
        isInningsComplete: scoreResult.isInningsComplete,
        isMatchComplete: scoreResult.isMatchComplete,
      },
      maxOvers: scoreResult.maxOvers || maxOvers,
      isOverComplete: scoreResult.isOverComplete,
      activeState,
      players: Array.from(playerStatsMap.values()),
      playerStats: Array.from(playerStatsMap.values()),
      recentEvents: events.slice(-15).reverse(),
    };
  }

  async updateActivePlayers(
    matchId: string,
    body: {
      strikerId?: string;
      nonStrikerId?: string;
      bowlerId?: string;
      innings?: string;
      battingTeamId?: string;
      bowlingTeamId?: string;
      maxOvers?: number;
    },
    userId: string,
    userRole: Role,
  ) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      select: { organizerId: true },
    });
    if (!match) throw new NotFoundException('Match not found');
    if (userRole !== Role.ADMIN && match.organizerId !== userId) {
      throw new ForbiddenException('Only the match organizer or admin can update active players');
    }

    const currentState = (await this.ensureActiveStateLoaded(matchId)) || {};
    const inningsChanged = !!(body.innings && currentState.innings && body.innings !== currentState.innings);
    const battingChanged = !!(body.battingTeamId && currentState.battingTeamId && body.battingTeamId !== currentState.battingTeamId);
    const shouldResetRosters = inningsChanged || battingChanged;

    const updated: ActivePlayerState = {
      strikerId: body.strikerId !== undefined ? (body.strikerId || undefined) : (shouldResetRosters ? undefined : currentState.strikerId),
      nonStrikerId: body.nonStrikerId !== undefined ? (body.nonStrikerId || undefined) : (shouldResetRosters ? undefined : currentState.nonStrikerId),
      bowlerId: body.bowlerId !== undefined ? (body.bowlerId || undefined) : (shouldResetRosters ? undefined : currentState.bowlerId),
      innings: body.innings || currentState.innings || 'INNINGS_1',
      battingTeamId: body.battingTeamId !== undefined ? (body.battingTeamId || undefined) : currentState.battingTeamId,
      bowlingTeamId: body.bowlingTeamId !== undefined ? (body.bowlingTeamId || undefined) : currentState.bowlingTeamId,
      maxOvers: body.maxOvers !== undefined ? Number(body.maxOvers) : currentState.maxOvers,
    };
    this.activePlayerStateStore.set(matchId, updated);
    this.saveActiveStateMap();
    if (this.prisma.matchActivePlayerState?.upsert) {
      await this.prisma.matchActivePlayerState.upsert({
        where: { matchId },
        create: { matchId, ...updated },
        update: { ...updated },
      }).catch((err) => this.logger.warn(`Failed to persist active player state: ${err?.message}`));
    }
    const scorecard = await this.getLiveScorecard(matchId);
    this.scoringGateway.broadcastMatchScoreUpdated(matchId, {
      success: true,
      matchId,
      score: scorecard.score,
      activeState: updated,
      timestamp: new Date().toISOString(),
    });
    return { success: true, activeState: updated, scorecard };
  }

  async getMatchEvents(matchId: string) {
    const events = await this.ensureMatchEventsLoaded(matchId);
    return events.filter((e) => !e.isReversed);
  }
}
