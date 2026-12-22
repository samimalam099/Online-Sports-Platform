import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  AcademyMembershipStatus,
  BookingStatus,
  Prisma,
  Role,
  TournamentStatus,
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import {
  DEFAULT_EXPORT_LIMIT,
  ExportQueryDto,
  MAX_EXPORT_LIMIT,
} from './dto/export-query.dto';
import {
  ExcelBuilderService,
  ExcelSheetSpec,
  GeneratedExcelFile,
} from './excel-builder.service';
import {
  ActiveStateRecord,
  AggregatedPlayerStat,
  ScoringEventRecord,
  SportExportProfile,
  createEmptyAggregatedStat,
  resolveSportExportProfile,
} from './sport-export-profiles';

const DATE_ONLY_RE = /^\d{4}-\d{2}-\d{2}$/;
const CURRENCY_FMT = '#,##0.00';
const DATE_FMT = 'yyyy-mm-dd hh:mm';

function parseDateRange(
  fromDate?: string,
  toDate?: string,
): { from?: Date; to?: Date } {
  const from = fromDate ? new Date(fromDate) : undefined;
  const to = toDate
    ? new Date(DATE_ONLY_RE.test(toDate) ? `${toDate}T23:59:59.999Z` : toDate)
    : undefined;

  if (from && Number.isNaN(from.getTime())) {
    throw new BadRequestException('Invalid fromDate');
  }
  if (to && Number.isNaN(to.getTime())) {
    throw new BadRequestException('Invalid toDate');
  }
  if (from && to && from > to) {
    throw new BadRequestException('fromDate must be less than or equal to toDate');
  }
  return { from, to };
}

function validateEnumStatus<T extends string>(
  raw: string | undefined,
  allowed: readonly T[],
  label: string,
): T | undefined {
  if (!raw) return undefined;
  const normalized = raw.trim().toUpperCase() as T;
  if (!allowed.includes(normalized)) {
    throw new BadRequestException(
      `Invalid ${label} status '${raw}'. Allowed: ${allowed.join(', ')}`,
    );
  }
  return normalized;
}

function resolveLimit(limit?: number): number {
  if (!limit) return DEFAULT_EXPORT_LIMIT;
  return Math.min(MAX_EXPORT_LIMIT, Math.max(1, limit));
}

function dateFilterLabel(from?: Date, to?: Date): string {
  if (!from && !to) return 'All dates';
  const f = from ? from.toISOString().slice(0, 10) : 'Start';
  const t = to ? to.toISOString().slice(0, 10) : 'Latest';
  return `${f} to ${t}`;
}

function formatOvers(legalBalls: number): string {
  return `${Math.floor(legalBalls / 6)}.${legalBalls % 6}`;
}

function parseOversToBalls(overs: string | null | undefined): number {
  if (!overs) return 0;
  const parts = String(overs).split('.');
  const full = parseInt(parts[0] || '0', 10) || 0;
  const balls = parseInt(parts[1] || '0', 10) || 0;
  return full * 6 + balls;
}

function isMissingTableError(err: unknown): boolean {
  return (
    typeof err === 'object' &&
    err !== null &&
    'code' in err &&
    (err as any).code === 'P2021'
  );
}

@Injectable()
export class ExportsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly excelBuilder: ExcelBuilderService,
  ) {}

  // =========================================================
  // ORGANIZER EXPORTS (NO PAYMENT OR ATTENDANCE DATA)
  // =========================================================

  async exportOrganizerTournaments(
    userId: string,
    role: Role,
    query: ExportQueryDto,
  ): Promise<GeneratedExcelFile> {
    const { from, to } = parseDateRange(query.fromDate, query.toDate);
    const status = validateEnumStatus(
      query.status,
      Object.values(TournamentStatus),
      'tournament',
    );
    const take = resolveLimit(query.limit);

    const where: Prisma.TournamentWhereInput = {
      ...(role === Role.ADMIN ? {} : { organizerId: userId }),
      ...(status ? { status } : {}),
      ...(from || to
        ? {
            startDate: {
              ...(from ? { gte: from } : {}),
              ...(to ? { lte: to } : {}),
            },
          }
        : {}),
    };

    const tournaments = await this.prisma.tournament.findMany({
      where,
      select: {
        id: true,
        name: true,
        format: true,
        status: true,
        city: true,
        startDate: true,
        endDate: true,
        maxTeams: true,
        sport: { select: { name: true } },
        organizer: { select: { name: true } },
        registrations: { select: { status: true } },
        _count: { select: { matches: true } },
      },
      orderBy: { startDate: 'desc' },
      take,
    });

    const rows = tournaments.map((t) => ({
      id: t.id,
      name: t.name,
      sport: t.sport?.name ?? '',
      organizer: t.organizer?.name ?? '',
      format: t.format,
      status: t.status,
      city: t.city ?? '',
      startDate: t.startDate,
      endDate: t.endDate,
      maxTeams: t.maxTeams,
      totalRegistrations: t.registrations.length,
      approvedTeams: t.registrations.filter((r) => r.status === 'APPROVED').length,
      totalMatches: t._count.matches,
    }));

    const sheets: ExcelSheetSpec[] = [
      {
        name: 'Tournaments',
        title: 'Organizer Tournaments Overview',
        subtitle: `Generated: ${new Date().toISOString()} | Range: ${dateFilterLabel(from, to)} | Tournaments: ${rows.length}`,
        columns: [
          { header: 'Tournament ID', key: 'id', width: 22 },
          { header: 'Name', key: 'name', width: 28 },
          { header: 'Sport', key: 'sport', width: 16 },
          { header: 'Organizer', key: 'organizer', width: 22 },
          { header: 'Format', key: 'format', width: 16 },
          { header: 'Status', key: 'status', width: 20 },
          { header: 'City', key: 'city', width: 16 },
          { header: 'Start Date', key: 'startDate', width: 20, numFmt: DATE_FMT },
          { header: 'End Date', key: 'endDate', width: 20, numFmt: DATE_FMT },
          { header: 'Max Teams', key: 'maxTeams', width: 12 },
          { header: 'Total Registrations', key: 'totalRegistrations', width: 18 },
          { header: 'Approved Teams', key: 'approvedTeams', width: 15 },
          { header: 'Total Matches', key: 'totalMatches', width: 14 },
        ],
        rows,
      },
    ];

    return this.excelBuilder.buildTempWorkbook(
      sheets,
      `organizer_tournaments_${new Date().toISOString().slice(0, 10)}`,
    );
  }

  async exportTournamentReport(
    tournamentId: string,
    userId: string,
    role: Role,
    query: ExportQueryDto,
  ): Promise<GeneratedExcelFile> {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
      select: {
        id: true,
        slug: true,
        name: true,
        organizerId: true,
        sportId: true,
        sport: { select: { id: true, name: true, slug: true } },
      },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament '${tournamentId}' not found`);
    }
    if (role !== Role.ADMIN && tournament.organizerId !== userId) {
      throw new ForbiddenException('You are not authorized to export this tournament');
    }

    const profile = resolveSportExportProfile(
      tournament.sport?.slug || tournament.sport?.name || '',
    );

    return this.buildOrganizerSportWorkbook({
      profile,
      scopeLabel: `Tournament: ${tournament.name}`,
      filePrefix: `organizer_${profile.key}_${tournament.slug || tournament.id}`,
      sportIdFilter: tournament.sportId,
      tournamentIdFilter: tournament.id,
      userId,
      role,
      query,
    });
  }

  async exportOrganizerSportReport(
    sportIdentifier: string,
    userId: string,
    role: Role,
    query: ExportQueryDto,
  ): Promise<GeneratedExcelFile> {
    const normalized = sportIdentifier.trim();
    const sport = await this.prisma.sport.findFirst({
      where: {
        OR: [
          { id: normalized },
          { slug: normalized.toLowerCase() },
          { name: normalized },
        ],
      },
      select: { id: true, name: true, slug: true },
    });

    // Resolve sport profile even if not yet seeded (throws 400 on unknown sport name).
    const profile = resolveSportExportProfile(
      sport?.slug || sport?.name || normalized,
    );

    return this.buildOrganizerSportWorkbook({
      profile,
      scopeLabel: `Sport: ${sport?.name || profile.displayName}${role === Role.ADMIN ? ' (All Organizers)' : ' (My Data)'}`,
      filePrefix: `organizer_${profile.key}_report`,
      sportIdFilter: sport?.id ?? null,
      tournamentIdFilter: null,
      userId,
      role,
      query,
    });
  }

  private async buildOrganizerSportWorkbook(params: {
    profile: SportExportProfile;
    scopeLabel: string;
    filePrefix: string;
    sportIdFilter: string | null;
    tournamentIdFilter: string | null;
    userId: string;
    role: Role;
    query: ExportQueryDto;
  }): Promise<GeneratedExcelFile> {
    const {
      profile,
      scopeLabel,
      filePrefix,
      sportIdFilter,
      tournamentIdFilter,
      userId,
      role,
      query,
    } = params;
    const { from, to } = parseDateRange(query.fromDate, query.toDate);
    const take = resolveLimit(query.limit);
    const statusFilter = validateEnumStatus(
      query.status,
      Object.values(TournamentStatus),
      'tournament',
    );

    // If caller requested a sport that has no matching row in MySQL `sports` table,
    // return a clean empty 4-sheet sport-specific workbook (zero fake data).
    const hasSportScope = Boolean(tournamentIdFilter || sportIdFilter);

    const registrations = hasSportScope
      ? await this.prisma.tournamentRegistration.findMany({
          where: {
            ...(tournamentIdFilter
              ? { tournamentId: tournamentIdFilter }
              : {
                  tournament: {
                    sportId: sportIdFilter!,
                    ...(role === Role.ADMIN ? {} : { organizerId: userId }),
                    ...(statusFilter ? { status: statusFilter } : {}),
                  },
                }),
            ...(from || to
              ? {
                  registeredAt: {
                    ...(from ? { gte: from } : {}),
                    ...(to ? { lte: to } : {}),
                  },
                }
              : {}),
          },
          select: {
            id: true,
            status: true,
            registeredAt: true,
            approvedAt: true,
            rejectionReason: true,
            rosterDetails: true,
            tournament: {
              select: { name: true, sport: { select: { name: true } } },
            },
            team: {
              select: {
                id: true,
                name: true,
                city: true,
                organizer: { select: { name: true, email: true, mobile: true } },
                members: {
                  select: {
                    status: true,
                    joinedAt: true,
                    player: {
                      select: {
                        id: true,
                        playerCode: true,
                        primaryPosition: true,
                        user: { select: { name: true, email: true, mobile: true } },
                      },
                    },
                  },
                },
              },
            },
          },
          orderBy: { registeredAt: 'desc' },
          take,
        })
      : [];

    const matches = hasSportScope
      ? await this.prisma.match.findMany({
          where: {
            ...(tournamentIdFilter
              ? { tournamentId: tournamentIdFilter }
              : {
                  sportId: sportIdFilter!,
                  ...(role === Role.ADMIN ? {} : { organizerId: userId }),
                }),
            ...(from || to
              ? {
                  scheduledAt: {
                    ...(from ? { gte: from } : {}),
                    ...(to ? { lte: to } : {}),
                  },
                }
              : {}),
          },
          select: {
            id: true,
            title: true,
            roundNumber: true,
            matchNumber: true,
            status: true,
            venue: true,
            city: true,
            scheduledAt: true,
            matchTeams: {
              select: {
                teamId: true,
                status: true,
                score: true,
                result: true,
                team: { select: { name: true } },
              },
              orderBy: { createdAt: 'asc' },
            },
            matchPlayers: {
              select: {
                teamId: true,
                role: true,
                selectionStatus: true,
                team: { select: { name: true } },
                player: {
                  select: {
                    id: true,
                    playerCode: true,
                    primaryPosition: true,
                    user: { select: { name: true, email: true, mobile: true } },
                  },
                },
              },
            },
          },
          orderBy: [{ roundNumber: 'asc' }, { matchNumber: 'asc' }, { scheduledAt: 'asc' }],
          take,
        })
      : [];

    const matchIds = matches.map((m) => m.id);

    // Fetch real persisted player match stats from MySQL
    const playerMatchStats =
      matchIds.length > 0
        ? await this.prisma.playerMatchStatistic.findMany({
            where: { matchId: { in: matchIds } },
            select: {
              playerId: true,
              runs: true,
              ballsFaced: true,
              fours: true,
              sixes: true,
              isOut: true,
              wickets: true,
              oversBowled: true,
              runsConceded: true,
              maidens: true,
              catches: true,
              runOuts: true,
              stumpings: true,
              goals: true,
              assists: true,
              minutesPlayed: true,
              cleanSheet: true,
              yellowCards: true,
              redCards: true,
              points: true,
              setsWon: true,
              setsLost: true,
              gamesWon: true,
              gamesLost: true,
              touchPoints: true,
              tacklePoints: true,
              customStats: true,
            },
          })
        : [];

    // Fetch persisted MySQL scoring events & active player states.
    // Gracefully report missing migration tables (P2021) without crashing or fabricating data.
    let scoringEvents: ScoringEventRecord[] = [];
    let activeStates: ActiveStateRecord[] = [];
    let missingScoringTablesNote = '';

    if (matchIds.length > 0) {
      try {
        scoringEvents = await this.prisma.matchScoringEvent.findMany({
          where: { matchId: { in: matchIds }, isReversed: false },
          select: {
            id: true,
            matchId: true,
            gameType: true,
            teamId: true,
            playerId: true,
            secondaryPlayerId: true,
            eventType: true,
            eventValue: true,
            period: true,
            sequenceNumber: true,
            metadata: true,
            isReversed: true,
            createdAt: true,
          },
          orderBy: [{ matchId: 'asc' }, { sequenceNumber: 'asc' }],
          take,
        });
      } catch (err) {
        if (isMissingTableError(err)) {
          missingScoringTablesNote =
            ' | WARNING: MySQL table match_scoring_events is not migrated in this database (apply 20261205010000_scoring_persistence_tables).';
        } else {
          throw err;
        }
      }

      try {
        activeStates = await this.prisma.matchActivePlayerState.findMany({
          where: { matchId: { in: matchIds } },
          select: {
            matchId: true,
            strikerId: true,
            nonStrikerId: true,
            bowlerId: true,
            innings: true,
            battingTeamId: true,
            bowlingTeamId: true,
            maxOvers: true,
          },
        });
      } catch (err) {
        if (!isMissingTableError(err)) {
          throw err;
        }
      }
    }

    // Build lookup maps for resolving names inside Live Scoring
    const playerNameById = new Map<string, string>();
    const teamNameById = new Map<string, string>();
    const statsByPlayerId = new Map<string, AggregatedPlayerStat>();
    const bowlerBallsByPlayer = new Map<string, number>();

    for (const s of playerMatchStats) {
      const acc = statsByPlayerId.get(s.playerId) ?? createEmptyAggregatedStat();
      acc.matchesRecorded += 1;
      acc.runs += s.runs || 0;
      acc.ballsFaced += s.ballsFaced || 0;
      acc.fours += s.fours || 0;
      acc.sixes += s.sixes || 0;
      if (s.isOut) acc.outs += 1;
      acc.wickets += s.wickets || 0;
      acc.runsConceded += s.runsConceded || 0;
      acc.maidens += s.maidens || 0;
      acc.catches += s.catches || 0;
      acc.runOuts += s.runOuts || 0;
      acc.stumpings += s.stumpings || 0;
      acc.goals += s.goals || 0;
      acc.assists += s.assists || 0;
      acc.minutesPlayed += s.minutesPlayed || 0;
      if (s.cleanSheet) acc.cleanSheets += 1;
      acc.yellowCards += s.yellowCards || 0;
      acc.redCards += s.redCards || 0;
      acc.points += s.points || 0;
      acc.setsWon += s.setsWon || 0;
      acc.setsLost += s.setsLost || 0;
      acc.gamesWon += s.gamesWon || 0;
      acc.gamesLost += s.gamesLost || 0;
      acc.touchPoints += s.touchPoints || 0;
      acc.tacklePoints += s.tacklePoints || 0;

      const custom = (s.customStats as Record<string, any>) || {};
      acc.bonusPoints += Number(custom.bonusPoints || 0);
      acc.threePointers += Number(custom.threePointers || 0);
      acc.freeThrows += Number(custom.freeThrows || 0);
      acc.fouls += Number(custom.fouls || 0);

      const prevBalls = bowlerBallsByPlayer.get(s.playerId) || 0;
      bowlerBallsByPlayer.set(s.playerId, prevBalls + parseOversToBalls(s.oversBowled));
      statsByPlayerId.set(s.playerId, acc);
    }

    for (const [playerId, acc] of statsByPlayerId.entries()) {
      const legalBalls = bowlerBallsByPlayer.get(playerId) || 0;
      acc.oversBowled = formatOvers(legalBalls);
      acc.strikeRate =
        acc.ballsFaced > 0
          ? Number(((acc.runs / acc.ballsFaced) * 100).toFixed(2))
          : 0;
      acc.economyRate =
        legalBalls > 0
          ? Number((acc.runsConceded / (legalBalls / 6)).toFixed(2))
          : 0;
    }

    // ---- Sheet 1: Team Registration (NO payment columns) ----
    const teamRegistrationRows = registrations.map((r) => {
      teamNameById.set(r.team.id, r.team.name);
      const rosterCount = Array.isArray(r.rosterDetails)
        ? r.rosterDetails.length
        : r.team.members.length;
      return {
        registrationId: r.id,
        tournamentName: r.tournament.name,
        sport: r.tournament.sport?.name ?? profile.displayName,
        teamName: r.team.name,
        city: r.team.city ?? '',
        contactName: r.team.organizer?.name ?? '',
        contactEmail: r.team.organizer?.email ?? '',
        contactMobile: r.team.organizer?.mobile ?? '',
        status: r.status,
        rosterCount,
        registeredAt: r.registeredAt,
        approvedAt: r.approvedAt,
        rejectionReason: r.rejectionReason ?? '',
      };
    });

    // ---- Sheet 2: Player List (deduplicated TeamMember + MatchPlayer + Roster JSON + sport stats) ----
    const playerRowMap = new Map<string, Record<string, unknown>>();
    const upsertPlayerRow = (
      dedupKey: string,
      playerId: string | null,
      base: {
        teamName: string;
        playerCode: string;
        playerName: string;
        email: string;
        mobile: string;
        role: string;
        position: string;
        status: string;
        source: string;
      },
    ) => {
      if (playerId && base.playerName) {
        playerNameById.set(playerId, base.playerName);
      }
      if (playerRowMap.has(dedupKey)) return;
      const stat =
        (playerId ? statsByPlayerId.get(playerId) : undefined) ??
        createEmptyAggregatedStat();
      playerRowMap.set(dedupKey, {
        ...base,
        ...profile.mapPlayerStats(stat),
      });
    };

    for (const r of registrations) {
      for (const m of r.team.members) {
        upsertPlayerRow(`${r.team.id}:${m.player.id}`, m.player.id, {
          teamName: r.team.name,
          playerCode: m.player.playerCode ?? '',
          playerName: m.player.user?.name ?? '',
          email: m.player.user?.email ?? '',
          mobile: m.player.user?.mobile ?? '',
          role: 'MEMBER',
          position: m.player.primaryPosition ?? '',
          status: m.status,
          source: 'TEAM_MEMBER',
        });
      }
      if (Array.isArray(r.rosterDetails)) {
        r.rosterDetails.forEach((entry: any, idx: number) => {
          if (!entry || typeof entry !== 'object') return;
          const pName = String(entry.name || entry.playerName || '').trim();
          const pId = entry.playerId || entry.id || null;
          if (!pName && !pId) return;
          const key = pId ? `${r.team.id}:${pId}` : `${r.team.id}:json:${pName.toLowerCase()}:${idx}`;
          upsertPlayerRow(key, pId ? String(pId) : null, {
            teamName: r.team.name,
            playerCode: String(entry.playerCode || ''),
            playerName: pName,
            email: String(entry.email || ''),
            mobile: String(entry.mobile || entry.phone || ''),
            role: String(entry.role || 'PLAYER'),
            position: String(entry.position || ''),
            status: r.status,
            source: 'ROSTER_JSON',
          });
        });
      }
    }

    for (const match of matches) {
      for (const mt of match.matchTeams) {
        teamNameById.set(mt.teamId, mt.team.name);
      }
      for (const mp of match.matchPlayers) {
        upsertPlayerRow(`${mp.teamId}:${mp.player.id}`, mp.player.id, {
          teamName: mp.team.name,
          playerCode: mp.player.playerCode ?? '',
          playerName: mp.player.user?.name ?? '',
          email: mp.player.user?.email ?? '',
          mobile: mp.player.user?.mobile ?? '',
          role: mp.role,
          position: mp.player.primaryPosition ?? '',
          status: mp.selectionStatus,
          source: 'MATCH_PLAYER',
        });
      }
    }

    const playerRows = Array.from(playerRowMap.values());

    // Group events & active states by matchId
    const eventsByMatch = new Map<string, ScoringEventRecord[]>();
    for (const evt of scoringEvents) {
      const list = eventsByMatch.get(evt.matchId) ?? [];
      list.push(evt);
      eventsByMatch.set(evt.matchId, list);
    }
    const activeStateByMatch = new Map<string, ActiveStateRecord>();
    for (const st of activeStates) {
      activeStateByMatch.set(st.matchId, st);
    }

    // ---- Sheet 3: Live Scoring (sport-specific events, NEVER DefaultSportsScoringStrategy) ----
    const liveScoringRows: Record<string, unknown>[] = [];
    for (const match of matches) {
      const home = match.matchTeams[0] ?? null;
      const away = match.matchTeams[1] ?? null;
      const mEvents = eventsByMatch.get(match.id) ?? [];

      const legalBallsByPeriod = new Map<string, number>();

      for (const evt of mEvents) {
        let runningOverBall: string | undefined;
        if (profile.key === 'cricket') {
          const period = (evt.period || 'INNINGS_1').toUpperCase();
          const type = (evt.eventType || '').toUpperCase();
          const extraType = String(evt.metadata?.extraType || '').toUpperCase();
          const isLegal =
            extraType !== 'WIDE' &&
            extraType !== 'NO_BALL' &&
            (['RUN', 'FOUR', 'SIX', 'DOT', 'WICKET'].includes(type) ||
              extraType === 'BYE' ||
              extraType === 'LEG_BYE');
          const count = (legalBallsByPeriod.get(period) || 0) + (isLegal ? 1 : 0);
          legalBallsByPeriod.set(period, count);
          runningOverBall = formatOvers(count);
        }

        liveScoringRows.push(
          profile.mapLiveEvent({
            matchTitle: match.title,
            homeTeamId: home?.teamId ?? null,
            homeTeamName: home?.team.name ?? 'Team A',
            awayTeamId: away?.teamId ?? null,
            awayTeamName: away?.team.name ?? 'Team B',
            event: evt,
            runningOverBall,
            resolveTeamName: (teamId, meta) => {
              if (teamId && teamNameById.has(teamId)) return teamNameById.get(teamId)!;
              const tType = String(meta?.teamType || '').toUpperCase();
              if (tType === 'HOME' && home) return home.team.name;
              if (tType === 'AWAY' && away) return away.team.name;
              return teamId ?? '';
            },
            resolvePlayerName: (playerId) => {
              if (!playerId) return '';
              return playerNameById.get(playerId) ?? playerId;
            },
          }),
        );
      }
    }

    // ---- Sheet 4: Match Results (sport-specific result columns) ----
    const matchResultRows = matches.map((match) => {
      const home = match.matchTeams[0] ?? null;
      const away = match.matchTeams[1] ?? null;
      return profile.mapMatchResult({
        matchId: match.id,
        title: match.title,
        roundNumber: match.roundNumber,
        matchNumber: match.matchNumber,
        status: match.status,
        venue: match.venue ?? match.city ?? '',
        scheduledAt: match.scheduledAt,
        homeTeam: home
          ? {
              teamId: home.teamId,
              teamName: home.team.name,
              score: home.score,
              result: home.result,
              status: home.status,
            }
          : null,
        awayTeam: away
          ? {
              teamId: away.teamId,
              teamName: away.team.name,
              score: away.score,
              result: away.result,
              status: away.status,
            }
          : null,
        events: eventsByMatch.get(match.id) ?? [],
        activeState: activeStateByMatch.get(match.id) ?? null,
      });
    });

    const subtitleMeta = `${scopeLabel} | Sport: ${profile.displayName} | Range: ${dateFilterLabel(from, to)} | Generated: ${new Date().toISOString()}`;

    const sheets: ExcelSheetSpec[] = [
      {
        name: 'Team Registration',
        title: `${profile.displayName} — Team Registration`,
        subtitle: `${subtitleMeta} | Registrations: ${teamRegistrationRows.length}`,
        columns: [
          { header: 'Registration ID', key: 'registrationId', width: 22 },
          { header: 'Tournament', key: 'tournamentName', width: 24 },
          { header: 'Sport', key: 'sport', width: 15 },
          { header: 'Team Name', key: 'teamName', width: 22 },
          { header: 'City', key: 'city', width: 15 },
          { header: 'Team Contact', key: 'contactName', width: 20 },
          { header: 'Contact Email', key: 'contactEmail', width: 25 },
          { header: 'Contact Mobile', key: 'contactMobile', width: 16 },
          { header: 'Status', key: 'status', width: 14 },
          { header: 'Roster Size', key: 'rosterCount', width: 12 },
          { header: 'Registered At', key: 'registeredAt', width: 19, numFmt: DATE_FMT },
          { header: 'Approved At', key: 'approvedAt', width: 19, numFmt: DATE_FMT },
          { header: 'Rejection Reason', key: 'rejectionReason', width: 24 },
        ],
        rows: teamRegistrationRows,
      },
      {
        name: 'Player List',
        title: `${profile.displayName} — Player List & Sport Stats`,
        subtitle: `${subtitleMeta} | Players: ${playerRows.length}`,
        columns: [
          { header: 'Team Name', key: 'teamName', width: 22 },
          { header: 'Player Code', key: 'playerCode', width: 15 },
          { header: 'Player Name', key: 'playerName', width: 22 },
          { header: 'Email', key: 'email', width: 25 },
          { header: 'Mobile', key: 'mobile', width: 16 },
          { header: 'Role', key: 'role', width: 14 },
          { header: 'Position', key: 'position', width: 16 },
          { header: 'Status', key: 'status', width: 14 },
          { header: 'Data Source', key: 'source', width: 14 },
          ...profile.playerStatColumns,
        ],
        rows: playerRows,
      },
      {
        name: 'Live Scoring',
        title: `${profile.displayName} — Live Scoring Log`,
        subtitle: `${subtitleMeta} | Events: ${liveScoringRows.length} | Engine: ${profile.engineNote}${missingScoringTablesNote}`,
        columns: profile.liveScoringColumns,
        rows: liveScoringRows,
      },
      {
        name: 'Match Results',
        title: `${profile.displayName} — Match Results`,
        subtitle: `${subtitleMeta} | Matches: ${matchResultRows.length} | Engine: ${profile.engineNote}${missingScoringTablesNote}`,
        columns: profile.matchResultColumns,
        rows: matchResultRows,
      },
    ];

    return this.excelBuilder.buildTempWorkbook(
      sheets,
      `${filePrefix}_${new Date().toISOString().slice(0, 10)}`,
    );
  }

  // =========================================================
  // GROUND OWNER EXPORTS
  // =========================================================

  async exportGroundOwnerGrounds(
    userId: string,
    role: Role,
    query: ExportQueryDto,
  ): Promise<GeneratedExcelFile> {
    const take = resolveLimit(query.limit);
    const grounds = await this.prisma.ground.findMany({
      where: role === Role.ADMIN ? {} : { ownerId: userId },
      include: {
        owner: { select: { name: true, email: true } },
        bookings: {
          where: { bookingType: 'GROUND' },
          select: { status: true, amount: true },
        },
      },
      orderBy: { createdAt: 'desc' },
      take,
    });

    const rows = grounds.map((g) => {
      const confirmedBookings = g.bookings.filter(
        (b) => b.status === 'CONFIRMED' || b.status === 'COMPLETED',
      );
      const revenue = confirmedBookings.reduce((sum, b) => sum + Number(b.amount || 0), 0);
      return {
        id: g.id,
        name: g.name,
        owner: g.owner?.name ?? '',
        city: g.city,
        state: g.state,
        groundType: g.groundType,
        verificationStatus: g.verificationStatus,
        isActive: g.isActive ? 'YES' : 'NO',
        pricePerHour: g.pricePerHour,
        weekendPrice: g.weekendPrice ?? null,
        peakHourPrice: g.peakHourPrice ?? null,
        openingTime: g.openingTime,
        closingTime: g.closingTime,
        totalBookings: g.bookings.length,
        confirmedBookings: confirmedBookings.length,
        cancelledBookings: g.bookings.filter((b) => b.status === 'CANCELLED').length,
        grossBookingAmount: revenue,
      };
    });

    const sheets: ExcelSheetSpec[] = [
      {
        name: 'Grounds',
        title: 'Ground Owner Venues Report',
        subtitle: `Generated: ${new Date().toISOString()} | Venues: ${rows.length}`,
        columns: [
          { header: 'Ground ID', key: 'id', width: 22 },
          { header: 'Name', key: 'name', width: 26 },
          { header: 'Owner', key: 'owner', width: 20 },
          { header: 'City', key: 'city', width: 16 },
          { header: 'State', key: 'state', width: 16 },
          { header: 'Type', key: 'groundType', width: 14 },
          { header: 'Verification', key: 'verificationStatus', width: 20 },
          { header: 'Active', key: 'isActive', width: 10 },
          { header: 'Rate/Hr (INR)', key: 'pricePerHour', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Weekend Rate', key: 'weekendPrice', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Peak Rate', key: 'peakHourPrice', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Opens', key: 'openingTime', width: 10 },
          { header: 'Closes', key: 'closingTime', width: 10 },
          { header: 'Total Bookings', key: 'totalBookings', width: 14 },
          { header: 'Confirmed/Completed', key: 'confirmedBookings', width: 18 },
          { header: 'Cancelled', key: 'cancelledBookings', width: 12 },
          { header: 'Gross Amount (INR)', key: 'grossBookingAmount', width: 18, numFmt: CURRENCY_FMT },
        ],
        rows,
      },
    ];

    return this.excelBuilder.buildTempWorkbook(
      sheets,
      `ground_owner_venues_${new Date().toISOString().slice(0, 10)}`,
    );
  }

  async exportGroundOwnerBookings(
    userId: string,
    role: Role,
    query: ExportQueryDto,
  ): Promise<GeneratedExcelFile> {
    const { from, to } = parseDateRange(query.fromDate, query.toDate);
    const status = validateEnumStatus(
      query.status,
      Object.values(BookingStatus),
      'booking',
    );
    const take = resolveLimit(query.limit);

    if (query.groundId) {
      const ground = await this.prisma.ground.findUnique({
        where: { id: query.groundId },
        select: { id: true, ownerId: true },
      });
      if (!ground) {
        throw new NotFoundException(`Ground '${query.groundId}' not found`);
      }
      if (role !== Role.ADMIN && ground.ownerId !== userId) {
        throw new ForbiddenException('You are not authorized to export bookings for this ground');
      }
    }

    const where: Prisma.BookingWhereInput = {
      bookingType: 'GROUND',
      ...(query.groundId
        ? { groundId: query.groundId }
        : role === Role.ADMIN
          ? {}
          : { ground: { ownerId: userId } }),
      ...(status ? { status } : {}),
      ...(from || to
        ? {
            bookingDate: {
              ...(from ? { gte: from } : {}),
              ...(to ? { lte: to } : {}),
            },
          }
        : {}),
    };

    const bookings = await this.prisma.booking.findMany({
      where,
      // Explicit select avoids pulling unmigrated optional columns (e.g. resourceId/paymentId)
      // and keeps DB reads scoped strictly to exported fields.
      select: {
        id: true,
        venueName: true,
        city: true,
        bookingDate: true,
        startTime: true,
        endTime: true,
        status: true,
        amount: true,
        createdAt: true,
        ground: { select: { name: true, city: true } },
        user: { select: { name: true, email: true, mobile: true } },
        cancellationRequest: {
          select: {
            status: true,
            reason: true,
            cancelledAt: true,
            originalAmountPaise: true,
            refundPercentage: true,
            refundAmountPaise: true,
            retainedAmountPaise: true,
            nonRefundableFeePaise: true,
            refundTransactions: {
              select: { status: true, providerReference: true },
              orderBy: { createdAt: 'desc' },
              take: 1,
            },
          },
        },
      },
      orderBy: { bookingDate: 'desc' },
      take,
    });

    const bookingRows = bookings.map((b) => ({
      bookingId: b.id,
      groundName: b.ground?.name ?? b.venueName ?? '',
      city: b.ground?.city ?? b.city ?? '',
      customerName: b.user?.name ?? '',
      customerEmail: b.user?.email ?? '',
      customerMobile: b.user?.mobile ?? '',
      bookingDate: b.bookingDate,
      startTime: b.startTime,
      endTime: b.endTime,
      status: b.status,
      totalAmount: b.amount,
      createdAt: b.createdAt,
    }));

    const refundRows = bookings
      .filter((b) => b.cancellationRequest)
      .map((b) => {
        const cr = b.cancellationRequest!;
        const refundTx = cr.refundTransactions[0];
        return {
          bookingId: b.id,
          groundName: b.ground?.name ?? b.venueName ?? '',
          cancellationStatus: cr.status,
          reason: cr.reason,
          cancelledAt: cr.cancelledAt,
          originalAmount: cr.originalAmountPaise / 100,
          refundPercentage: cr.refundPercentage,
          refundAmount: cr.refundAmountPaise / 100,
          retainedAmount: cr.retainedAmountPaise / 100,
          nonRefundableFee: cr.nonRefundableFeePaise / 100,
          refundTxStatus: refundTx?.status ?? '',
          refundReference: refundTx?.providerReference ?? '',
        };
      });

    const confirmedTotal = bookings
      .filter((b) => b.status === 'CONFIRMED' || b.status === 'COMPLETED')
      .reduce((sum, b) => sum + Number(b.amount || 0), 0);
    const totalRefunded = refundRows.reduce((sum, r) => sum + r.refundAmount, 0);

    const summaryRows = [
      { metric: 'Date Range', value: dateFilterLabel(from, to) },
      { metric: 'Ground Filter', value: query.groundId ?? 'All authorized grounds' },
      { metric: 'Status Filter', value: status ?? 'All statuses' },
      { metric: 'Total Bookings Exported', value: bookingRows.length },
      { metric: 'Confirmed / Completed Count', value: bookings.filter((b) => b.status === 'CONFIRMED' || b.status === 'COMPLETED').length },
      { metric: 'Cancelled Count', value: bookings.filter((b) => b.status === 'CANCELLED').length },
      { metric: 'Confirmed/Completed Gross Amount (INR)', value: confirmedTotal },
      { metric: 'Total Cancellation Refund Amount (INR)', value: totalRefunded },
      { metric: 'Generated At (UTC)', value: new Date().toISOString() },
    ];

    const sheets: ExcelSheetSpec[] = [
      {
        name: 'Summary',
        title: 'Ground Owner Bookings Summary',
        columns: [
          { header: 'Metric', key: 'metric', width: 38 },
          { header: 'Value', key: 'value', width: 30 },
        ],
        rows: summaryRows,
      },
      {
        name: 'Bookings',
        title: 'Ground Bookings',
        columns: [
          { header: 'Booking ID', key: 'bookingId', width: 22 },
          { header: 'Ground', key: 'groundName', width: 24 },
          { header: 'City', key: 'city', width: 14 },
          { header: 'Customer Name', key: 'customerName', width: 20 },
          { header: 'Email', key: 'customerEmail', width: 26 },
          { header: 'Mobile', key: 'customerMobile', width: 16 },
          { header: 'Booking Date', key: 'bookingDate', width: 18, numFmt: DATE_FMT },
          { header: 'Start', key: 'startTime', width: 10 },
          { header: 'End', key: 'endTime', width: 10 },
          { header: 'Status', key: 'status', width: 14 },
          { header: 'Total Amount (INR)', key: 'totalAmount', width: 18, numFmt: CURRENCY_FMT },
          { header: 'Created At', key: 'createdAt', width: 20, numFmt: DATE_FMT },
        ],
        rows: bookingRows,
      },
      {
        name: 'Cancellations & Refunds',
        title: 'Cancellations & Refund Details',
        columns: [
          { header: 'Booking ID', key: 'bookingId', width: 22 },
          { header: 'Ground', key: 'groundName', width: 22 },
          { header: 'Status', key: 'cancellationStatus', width: 16 },
          { header: 'Reason', key: 'reason', width: 28 },
          { header: 'Cancelled At', key: 'cancelledAt', width: 20, numFmt: DATE_FMT },
          { header: 'Original (INR)', key: 'originalAmount', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Refund %', key: 'refundPercentage', width: 10 },
          { header: 'Refund (INR)', key: 'refundAmount', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Retained (INR)', key: 'retainedAmount', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Non-Ref Fee (INR)', key: 'nonRefundableFee', width: 16, numFmt: CURRENCY_FMT },
          { header: 'Refund Tx Status', key: 'refundTxStatus', width: 16 },
          { header: 'Provider Ref', key: 'refundReference', width: 22 },
        ],
        rows: refundRows,
      },
    ];

    return this.excelBuilder.buildTempWorkbook(
      sheets,
      `ground_bookings_${query.groundId || 'all'}_${new Date().toISOString().slice(0, 10)}`,
    );
  }

  // =========================================================
  // ACADEMY OWNER EXPORTS
  // =========================================================

  async exportAcademyOwnerAcademies(
    userId: string,
    role: Role,
    query: ExportQueryDto,
  ): Promise<GeneratedExcelFile> {
    const take = resolveLimit(query.limit);
    const academies = await this.prisma.academy.findMany({
      where: role === Role.ADMIN ? {} : { ownerId: userId },
      include: {
        owner: { select: { name: true, email: true } },
        academySports: { include: { sport: { select: { name: true } } } },
        memberships: { select: { status: true, fee: true } },
        _count: { select: { coaches: true, sessions: true } },
      },
      orderBy: { createdAt: 'desc' },
      take,
    });

    const rows = academies.map((a) => ({
      id: a.id,
      name: a.academyName,
      owner: a.owner?.name ?? '',
      city: a.city ?? '',
      state: a.state ?? '',
      verificationStatus: a.verificationStatus,
      isActive: a.isActive ? 'YES' : 'NO',
      sports: a.academySports.map((s) => s.sport.name).join(', '),
      totalMembers: a.memberships.length,
      activeMembers: a.memberships.filter((m) => m.status === 'ACTIVE').length,
      pendingMembers: a.memberships.filter((m) => m.status === 'PENDING').length,
      coachesCount: a._count.coaches,
      sessionsCount: a._count.sessions,
      membershipFeeTotal: a.memberships
        .filter((m) => m.status === 'ACTIVE')
        .reduce((sum, m) => sum + Number(m.fee || 0), 0),
    }));

    const sheets: ExcelSheetSpec[] = [
      {
        name: 'Academies',
        title: 'Academy Owner Overview Report',
        subtitle: `Generated: ${new Date().toISOString()} | Academies: ${rows.length}`,
        columns: [
          { header: 'Academy ID', key: 'id', width: 22 },
          { header: 'Name', key: 'name', width: 28 },
          { header: 'Owner', key: 'owner', width: 20 },
          { header: 'City', key: 'city', width: 16 },
          { header: 'State', key: 'state', width: 16 },
          { header: 'Verification', key: 'verificationStatus', width: 16 },
          { header: 'Active', key: 'isActive', width: 10 },
          { header: 'Sports', key: 'sports', width: 26 },
          { header: 'Total Members', key: 'totalMembers', width: 14 },
          { header: 'Active Members', key: 'activeMembers', width: 15 },
          { header: 'Pending Members', key: 'pendingMembers', width: 15 },
          { header: 'Coaches', key: 'coachesCount', width: 10 },
          { header: 'Sessions', key: 'sessionsCount', width: 10 },
          { header: 'Active Fee Value (INR)', key: 'membershipFeeTotal', width: 20, numFmt: CURRENCY_FMT },
        ],
        rows,
      },
    ];

    return this.excelBuilder.buildTempWorkbook(
      sheets,
      `academy_owner_overview_${new Date().toISOString().slice(0, 10)}`,
    );
  }

  async exportAcademyReport(
    academyId: string,
    userId: string,
    role: Role,
    query: ExportQueryDto,
  ): Promise<GeneratedExcelFile> {
    const { from, to } = parseDateRange(query.fromDate, query.toDate);
    const memberStatus = validateEnumStatus(
      query.status,
      Object.values(AcademyMembershipStatus),
      'academy membership',
    );
    const take = resolveLimit(query.limit);

    const academy = await this.prisma.academy.findUnique({
      where: { id: academyId },
      include: {
        owner: { select: { name: true, email: true } },
        academySports: { include: { sport: { select: { name: true } } } },
      },
    });

    if (!academy) {
      throw new NotFoundException(`Academy '${academyId}' not found`);
    }
    if (role !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You are not authorized to export this academy');
    }

    const [memberships, sessions, coaches] = await Promise.all([
      this.prisma.academyMembership.findMany({
        where: {
          academyId,
          ...(memberStatus ? { status: memberStatus } : {}),
        },
        include: {
          player: {
            include: {
              user: { select: { id: true, name: true, email: true, mobile: true } },
            },
          },
          sport: { select: { name: true } },
        },
        orderBy: { joinedAt: 'desc' },
        take,
      }),
      this.prisma.academySession.findMany({
        where: { academyId },
        include: {
          sport: { select: { name: true } },
          coach: { include: { user: { select: { name: true } } } },
        },
        orderBy: [{ dayOfWeek: 'asc' }, { startTime: 'asc' }],
        take,
      }),
      this.prisma.academyCoach.findMany({
        where: { academyId },
        include: {
          coach: {
            include: {
              user: { select: { name: true, email: true, mobile: true } },
              sport: { select: { name: true } },
            },
          },
        },
        orderBy: { joinedAt: 'desc' },
        take,
      }),
    ]);

    const activeCoachIds = coaches
      .filter((c) => c.status === 'ACTIVE')
      .map((c) => c.coachId);

    const attendances =
      activeCoachIds.length > 0
        ? await this.prisma.attendance.findMany({
            where: {
              session: {
                coachId: { in: activeCoachIds },
                ...(from || to
                  ? {
                      date: {
                        ...(from ? { gte: from.toISOString().slice(0, 10) } : {}),
                        ...(to ? { lte: to.toISOString().slice(0, 10) } : {}),
                      },
                    }
                  : {}),
              },
            },
            include: {
              session: {
                include: {
                  coach: { include: { user: { select: { name: true } } } },
                  sport: { select: { name: true } },
                },
              },
              player: { select: { name: true, email: true, mobile: true } },
            },
            orderBy: { createdAt: 'desc' },
            take,
          })
        : [];

    const summaryRows = [
      { metric: 'Academy Name', value: academy.academyName },
      { metric: 'Owner', value: academy.owner?.name ?? '' },
      { metric: 'City', value: academy.city ?? '' },
      { metric: 'Verification Status', value: academy.verificationStatus },
      { metric: 'Sports', value: academy.academySports.map((s) => s.sport.name).join(', ') },
      { metric: 'Total Students Exported', value: memberships.length },
      { metric: 'Active Students', value: memberships.filter((m) => m.status === 'ACTIVE').length },
      { metric: 'Pending Students', value: memberships.filter((m) => m.status === 'PENDING').length },
      { metric: 'Assigned Coaches', value: coaches.length },
      { metric: 'Scheduled Academy Sessions', value: sessions.length },
      { metric: 'Persisted MySQL Attendance Rows', value: attendances.length },
      {
        metric: 'Attendance Data Source Note',
        value:
          'Reads persisted MySQL attendances for ACTIVE academy coaches\' training_sessions. Volatile in-memory academy session attendance is intentionally excluded.',
      },
      { metric: 'Generated At (UTC)', value: new Date().toISOString() },
    ];

    const studentRows = memberships.map((m) => ({
      membershipId: m.id,
      studentName: m.player?.user?.name ?? '',
      email: m.player?.user?.email ?? '',
      mobile: m.player?.user?.mobile ?? '',
      playerCode: m.player?.playerCode ?? '',
      sport: m.sport?.name ?? '',
      status: m.status,
      planName: m.planName ?? '',
      fee: m.fee,
      joinedAt: m.joinedAt,
      startDate: m.startDate,
      endDate: m.endDate,
    }));

    const sessionRows = sessions.map((s) => ({
      sessionId: s.id,
      title: s.title,
      sport: s.sport?.name ?? '',
      coach: s.coach?.user?.name ?? '',
      dayOfWeek: s.dayOfWeek,
      startTime: s.startTime,
      endTime: s.endTime,
      durationMinutes: s.durationMinutes,
      capacity: s.capacity,
      price: s.price,
      isActive: s.isActive ? 'YES' : 'NO',
    }));

    const coachRows = coaches.map((c) => ({
      coachId: c.coachId,
      name: c.coach?.user?.name ?? '',
      email: c.coach?.user?.email ?? '',
      mobile: c.coach?.user?.mobile ?? '',
      primarySport: c.coach?.sport?.name ?? '',
      role: c.role,
      status: c.status,
      joinedAt: c.joinedAt,
    }));

    const attendanceRows = attendances.map((a) => ({
      attendanceId: a.id,
      sessionDate: a.session?.date ?? '',
      sessionTitle: a.session?.title ?? '',
      sport: a.session?.sport?.name ?? '',
      coach: a.session?.coach?.user?.name ?? '',
      playerName: a.player?.name ?? '',
      playerEmail: a.player?.email ?? '',
      status: a.status,
      remarks: a.remarks ?? '',
      recordedAt: a.createdAt,
    }));

    const sheets: ExcelSheetSpec[] = [
      {
        name: 'Summary',
        title: `Academy Report: ${academy.academyName}`,
        subtitle: `Source: Playxera MySQL Database | Attendance Range: ${dateFilterLabel(from, to)}`,
        columns: [
          { header: 'Metric', key: 'metric', width: 34 },
          { header: 'Value', key: 'value', width: 64 },
        ],
        rows: summaryRows,
      },
      {
        name: 'Students',
        title: 'Academy Student Memberships',
        columns: [
          { header: 'Membership ID', key: 'membershipId', width: 22 },
          { header: 'Student Name', key: 'studentName', width: 22 },
          { header: 'Email', key: 'email', width: 26 },
          { header: 'Mobile', key: 'mobile', width: 16 },
          { header: 'Player Code', key: 'playerCode', width: 16 },
          { header: 'Sport', key: 'sport', width: 16 },
          { header: 'Status', key: 'status', width: 14 },
          { header: 'Plan', key: 'planName', width: 18 },
          { header: 'Fee (INR)', key: 'fee', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Joined At', key: 'joinedAt', width: 20, numFmt: DATE_FMT },
          { header: 'Start Date', key: 'startDate', width: 20, numFmt: DATE_FMT },
          { header: 'End Date', key: 'endDate', width: 20, numFmt: DATE_FMT },
        ],
        rows: studentRows,
      },
      {
        name: 'Sessions',
        title: 'Academy Training Sessions / Batches',
        columns: [
          { header: 'Session ID', key: 'sessionId', width: 22 },
          { header: 'Title', key: 'title', width: 26 },
          { header: 'Sport', key: 'sport', width: 16 },
          { header: 'Coach', key: 'coach', width: 20 },
          { header: 'Day', key: 'dayOfWeek', width: 14 },
          { header: 'Start', key: 'startTime', width: 10 },
          { header: 'End', key: 'endTime', width: 10 },
          { header: 'Minutes', key: 'durationMinutes', width: 10 },
          { header: 'Capacity', key: 'capacity', width: 10 },
          { header: 'Price (INR)', key: 'price', width: 14, numFmt: CURRENCY_FMT },
          { header: 'Active', key: 'isActive', width: 10 },
        ],
        rows: sessionRows,
      },
      {
        name: 'Coaches',
        title: 'Assigned Academy Coaches',
        columns: [
          { header: 'Coach ID', key: 'coachId', width: 22 },
          { header: 'Name', key: 'name', width: 22 },
          { header: 'Email', key: 'email', width: 26 },
          { header: 'Mobile', key: 'mobile', width: 16 },
          { header: 'Primary Sport', key: 'primarySport', width: 16 },
          { header: 'Academy Role', key: 'role', width: 16 },
          { header: 'Status', key: 'status', width: 12 },
          { header: 'Joined At', key: 'joinedAt', width: 20, numFmt: DATE_FMT },
        ],
        rows: coachRows,
      },
      {
        name: 'Attendance',
        title: 'Persisted Training Session Attendance (MySQL)',
        columns: [
          { header: 'Attendance ID', key: 'attendanceId', width: 22 },
          { header: 'Session Date', key: 'sessionDate', width: 14 },
          { header: 'Session Title', key: 'sessionTitle', width: 26 },
          { header: 'Sport', key: 'sport', width: 16 },
          { header: 'Coach', key: 'coach', width: 20 },
          { header: 'Player Name', key: 'playerName', width: 22 },
          { header: 'Player Email', key: 'playerEmail', width: 26 },
          { header: 'Status', key: 'status', width: 12 },
          { header: 'Remarks', key: 'remarks', width: 26 },
          { header: 'Recorded At', key: 'recordedAt', width: 20, numFmt: DATE_FMT },
        ],
        rows: attendanceRows,
      },
    ];

    return this.excelBuilder.buildTempWorkbook(
      sheets,
      `academy_${academy.slug || academy.id}_${new Date().toISOString().slice(0, 10)}`,
    );
  }
}
