import { BadRequestException } from '@nestjs/common';
import { CricketScoringStrategy } from '../matches/scoring-strategies/cricket-scoring.strategy';
import { FootballScoringStrategy } from '../matches/scoring-strategies/football-scoring.strategy';
import { ExcelColumnSpec } from './excel-builder.service';

export type SportEngineStatus = 'STRATEGY' | 'EVENT_STATS_ONLY' | 'EVENT_LOG_ONLY';

export interface ScoringEventRecord {
  id: string;
  matchId: string;
  gameType: string;
  teamId: string | null;
  playerId: string | null;
  secondaryPlayerId: string | null;
  eventType: string;
  eventValue: number;
  period: string;
  sequenceNumber: number;
  metadata: any;
  isReversed: boolean;
  createdAt: Date;
}

export interface ActiveStateRecord {
  matchId: string;
  strikerId: string | null;
  nonStrikerId: string | null;
  bowlerId: string | null;
  innings: string | null;
  battingTeamId: string | null;
  bowlingTeamId: string | null;
  maxOvers: number | null;
}

export interface MatchTeamSummary {
  teamId: string;
  teamName: string;
  score: string | null;
  result: string | null;
  status: string;
}

export interface MatchExportContext {
  matchId: string;
  title: string;
  roundNumber: number | null;
  matchNumber: number | null;
  status: string;
  venue: string;
  scheduledAt: Date;
  homeTeam: MatchTeamSummary | null;
  awayTeam: MatchTeamSummary | null;
  events: ScoringEventRecord[]; // active (non-reversed), ordered by sequenceNumber asc
  activeState: ActiveStateRecord | null;
}

export interface LiveEventContext {
  matchTitle: string;
  homeTeamId: string | null;
  homeTeamName: string;
  awayTeamId: string | null;
  awayTeamName: string;
  event: ScoringEventRecord;
  resolveTeamName: (teamId: string | null | undefined, meta?: any) => string;
  resolvePlayerName: (playerId: string | null | undefined) => string;
  runningOverBall?: string;
}

export interface SportExportProfile {
  key: string;
  displayName: string;
  aliases: string[];
  engineStatus: SportEngineStatus;
  engineNote: string;
  playerStatColumns: ExcelColumnSpec[];
  liveScoringColumns: ExcelColumnSpec[];
  matchResultColumns: ExcelColumnSpec[];
  mapPlayerStats: (stat: AggregatedPlayerStat) => Record<string, unknown>;
  mapLiveEvent: (ctx: LiveEventContext) => Record<string, unknown>;
  mapMatchResult: (ctx: MatchExportContext) => Record<string, unknown>;
}

export interface AggregatedPlayerStat {
  runs: number;
  ballsFaced: number;
  fours: number;
  sixes: number;
  strikeRate: number;
  outs: number;
  wickets: number;
  oversBowled: string;
  runsConceded: number;
  maidens: number;
  economyRate: number;
  catches: number;
  runOuts: number;
  stumpings: number;
  goals: number;
  assists: number;
  minutesPlayed: number;
  cleanSheets: number;
  yellowCards: number;
  redCards: number;
  points: number;
  setsWon: number;
  setsLost: number;
  gamesWon: number;
  gamesLost: number;
  touchPoints: number;
  tacklePoints: number;
  bonusPoints: number;
  threePointers: number;
  freeThrows: number;
  fouls: number;
  matchesRecorded: number;
}

const cricketStrategy = new CricketScoringStrategy();
const footballStrategy = new FootballScoringStrategy();

const DATE_FMT = 'yyyy-mm-dd hh:mm';

const BASE_LIVE_PREFIX: ExcelColumnSpec[] = [
  { header: 'Match', key: 'matchTitle', width: 24 },
  { header: 'Seq #', key: 'seq', width: 8 },
  { header: 'Event Time', key: 'eventTime', width: 19, numFmt: DATE_FMT },
];

const BASE_RESULT_PREFIX: ExcelColumnSpec[] = [
  { header: 'Match ID', key: 'matchId', width: 20 },
  { header: 'Round', key: 'round', width: 8 },
  { header: 'Match #', key: 'matchNumber', width: 9 },
  { header: 'Title', key: 'title', width: 24 },
  { header: 'Status', key: 'status', width: 14 },
  { header: 'Scheduled At', key: 'scheduledAt', width: 19, numFmt: DATE_FMT },
  { header: 'Venue', key: 'venue', width: 20 },
  { header: 'Team A', key: 'teamA', width: 18 },
  { header: 'Team B', key: 'teamB', width: 18 },
];

const BASE_RESULT_SUFFIX: ExcelColumnSpec[] = [
  { header: 'Recorded Result', key: 'recordedResult', width: 28 },
  { header: 'Active Events', key: 'eventCount', width: 13 },
];

function isAwayEvent(evt: ScoringEventRecord, ctx: MatchExportContext): boolean {
  if (evt.teamId && ctx.awayTeam?.teamId && evt.teamId === ctx.awayTeam.teamId) {
    return true;
  }
  if (evt.teamId && ctx.homeTeam?.teamId && evt.teamId === ctx.homeTeam.teamId) {
    return false;
  }
  const metaTeamType = String(evt.metadata?.teamType || '').toUpperCase();
  return metaTeamType === 'AWAY';
}

function countByType(
  events: ScoringEventRecord[],
  ctx: MatchExportContext,
  types: string[],
  mode: 'COUNT' | 'SUM' = 'COUNT',
): { a: number; b: number } {
  const set = new Set(types.map((t) => t.toUpperCase()));
  let a = 0;
  let b = 0;
  for (const evt of events) {
    if (evt.isReversed) continue;
    const t = (evt.eventType || '').toUpperCase();
    if (!set.has(t)) continue;
    const delta = mode === 'SUM' ? Number(evt.eventValue || 0) : 1;
    if (isAwayEvent(evt, ctx)) b += delta;
    else a += delta;
  }
  return { a, b };
}

function sumAllPositiveScoreEvents(
  events: ScoringEventRecord[],
  ctx: MatchExportContext,
  excludedTypes: string[],
): { a: number; b: number } {
  const excluded = new Set(excludedTypes.map((t) => t.toUpperCase()));
  let a = 0;
  let b = 0;
  for (const evt of events) {
    if (evt.isReversed) continue;
    const t = (evt.eventType || '').toUpperCase();
    if (excluded.has(t)) continue;
    const val = Number(evt.eventValue || 0);
    if (t === 'DEDUCT' || t === 'MINUS') {
      const dec = Math.abs(val || 1);
      if (isAwayEvent(evt, ctx)) b = Math.max(0, b - dec);
      else a = Math.max(0, a - dec);
    } else {
      if (isAwayEvent(evt, ctx)) b += val;
      else a += val;
    }
  }
  return { a, b };
}

function baseResultFields(ctx: MatchExportContext) {
  return {
    matchId: ctx.matchId,
    round: ctx.roundNumber ?? '',
    matchNumber: ctx.matchNumber ?? '',
    title: ctx.title,
    status: ctx.status,
    scheduledAt: ctx.scheduledAt,
    venue: ctx.venue,
    teamA: ctx.homeTeam?.teamName ?? '',
    teamB: ctx.awayTeam?.teamName ?? '',
    recordedResult: ctx.homeTeam?.result || ctx.awayTeam?.result || '',
    eventCount: ctx.events.length,
  };
}

function buildDisciplineProfile(cfg: {
  key: string;
  displayName: string;
  aliases?: string[];
  engineStatus?: SportEngineStatus;
  engineNote: string;
  periodLabel: string;
  participantLabel: string;
  eventTypesHint: string;
  valueLabel: string;
  metricA: { label: string; types: string[]; mode?: 'COUNT' | 'SUM' };
  metricB?: { label: string; types: string[]; mode?: 'COUNT' | 'SUM' };
  metricC?: { label: string; types: string[]; mode?: 'COUNT' | 'SUM' };
  metricD?: { label: string; types: string[]; mode?: 'COUNT' | 'SUM' };
  playerStatMode?: 'RACKET' | 'POINTS' | 'CARDS_GOALS' | 'NONE';
  extraLiveKeys?: ExcelColumnSpec[];
}): SportExportProfile {
  const playerStatColumns: ExcelColumnSpec[] =
    cfg.playerStatMode === 'RACKET'
      ? [
          { header: 'Sets Won', key: 'ps_setsWon', width: 10 },
          { header: 'Sets Lost', key: 'ps_setsLost', width: 10 },
          { header: 'Games Won', key: 'ps_gamesWon', width: 11 },
          { header: 'Games Lost', key: 'ps_gamesLost', width: 11 },
          { header: 'Points', key: 'ps_points', width: 10 },
        ]
      : cfg.playerStatMode === 'CARDS_GOALS'
        ? [
            { header: 'Goals', key: 'ps_goals', width: 9 },
            { header: 'Assists', key: 'ps_assists', width: 9 },
            { header: 'Yellow Cards', key: 'ps_yellowCards', width: 13 },
            { header: 'Red Cards', key: 'ps_redCards', width: 11 },
          ]
        : cfg.playerStatMode === 'POINTS'
          ? [{ header: 'Recorded Points', key: 'ps_points', width: 15 }]
          : [{ header: 'Matches w/ Stats', key: 'ps_matches', width: 16 }];

  const resultMetrics: ExcelColumnSpec[] = [
    { header: `Team A ${cfg.metricA.label}`, key: 'mA_a', width: 16 },
    { header: `Team B ${cfg.metricA.label}`, key: 'mA_b', width: 16 },
  ];
  if (cfg.metricB) {
    resultMetrics.push(
      { header: `Team A ${cfg.metricB.label}`, key: 'mB_a', width: 16 },
      { header: `Team B ${cfg.metricB.label}`, key: 'mB_b', width: 16 },
    );
  }
  if (cfg.metricC) {
    resultMetrics.push(
      { header: `Team A ${cfg.metricC.label}`, key: 'mC_a', width: 16 },
      { header: `Team B ${cfg.metricC.label}`, key: 'mC_b', width: 16 },
    );
  }
  if (cfg.metricD) {
    resultMetrics.push(
      { header: `Team A ${cfg.metricD.label}`, key: 'mD_a', width: 16 },
      { header: `Team B ${cfg.metricD.label}`, key: 'mD_b', width: 16 },
    );
  }

  return {
    key: cfg.key,
    displayName: cfg.displayName,
    aliases: cfg.aliases ?? [],
    engineStatus: cfg.engineStatus ?? 'EVENT_LOG_ONLY',
    engineNote: cfg.engineNote,
    playerStatColumns,
    liveScoringColumns: [
      ...BASE_LIVE_PREFIX,
      { header: cfg.periodLabel, key: 'period', width: 16 },
      { header: 'Team / Side', key: 'teamName', width: 20 },
      { header: cfg.participantLabel, key: 'playerName', width: 22 },
      { header: `Event (${cfg.eventTypesHint})`, key: 'eventType', width: 24 },
      { header: cfg.valueLabel, key: 'eventValue', width: 14 },
      ...(cfg.extraLiveKeys ?? []),
      { header: 'Metadata / Notes', key: 'notes', width: 30 },
    ],
    matchResultColumns: [
      ...BASE_RESULT_PREFIX,
      { header: 'Team A Stored Score', key: 'storedA', width: 17 },
      { header: 'Team B Stored Score', key: 'storedB', width: 17 },
      ...resultMetrics,
      ...BASE_RESULT_SUFFIX,
    ],
    mapPlayerStats: (stat) =>
      cfg.playerStatMode === 'RACKET'
        ? {
            ps_setsWon: stat.setsWon,
            ps_setsLost: stat.setsLost,
            ps_gamesWon: stat.gamesWon,
            ps_gamesLost: stat.gamesLost,
            ps_points: stat.points,
          }
        : cfg.playerStatMode === 'CARDS_GOALS'
          ? {
              ps_goals: stat.goals,
              ps_assists: stat.assists,
              ps_yellowCards: stat.yellowCards,
              ps_redCards: stat.redCards,
            }
          : cfg.playerStatMode === 'POINTS'
            ? { ps_points: stat.points }
            : { ps_matches: stat.matchesRecorded },
    mapLiveEvent: (ctx) => ({
      matchTitle: ctx.matchTitle,
      seq: ctx.event.sequenceNumber,
      eventTime: ctx.event.createdAt,
      period: ctx.event.period,
      teamName: ctx.resolveTeamName(ctx.event.teamId, ctx.event.metadata),
      playerName: ctx.resolvePlayerName(ctx.event.playerId || ctx.event.metadata?.playerId),
      eventType: ctx.event.eventType,
      eventValue: ctx.event.eventValue,
      metaDetail: ctx.event.metadata?.detail ?? ctx.event.metadata?.label ?? '',
      notes: ctx.event.metadata ? JSON.stringify(ctx.event.metadata) : '',
    }),
    mapMatchResult: (ctx) => {
      const mA = countByType(ctx.events, ctx, cfg.metricA.types, cfg.metricA.mode ?? 'COUNT');
      const mB = cfg.metricB
        ? countByType(ctx.events, ctx, cfg.metricB.types, cfg.metricB.mode ?? 'COUNT')
        : null;
      const mC = cfg.metricC
        ? countByType(ctx.events, ctx, cfg.metricC.types, cfg.metricC.mode ?? 'COUNT')
        : null;
      const mD = cfg.metricD
        ? countByType(ctx.events, ctx, cfg.metricD.types, cfg.metricD.mode ?? 'COUNT')
        : null;
      return {
        ...baseResultFields(ctx),
        storedA: ctx.homeTeam?.score ?? '',
        storedB: ctx.awayTeam?.score ?? '',
        mA_a: mA.a,
        mA_b: mA.b,
        ...(mB ? { mB_a: mB.a, mB_b: mB.b } : {}),
        ...(mC ? { mC_a: mC.a, mC_b: mC.b } : {}),
        ...(mD ? { mD_a: mD.a, mD_b: mD.b } : {}),
      };
    },
  };
}

// =====================================================================
// DEDICATED REAL-STRATEGY PROFILES (CRICKET & FOOTBALL)
// =====================================================================

const CRICKET_PROFILE: SportExportProfile = {
  key: 'cricket',
  displayName: 'Cricket',
  aliases: ['box-cricket', 'box cricket', 'leather-cricket', 'leather cricket', 'tennis-cricket', 'tennis cricket', 't20', 'odi'],
  engineStatus: 'STRATEGY',
  engineNote: 'Uses real CricketScoringStrategy (runs, wickets, overs, extras, maxOvers).',
  playerStatColumns: [
    { header: 'Runs', key: 'ps_runs', width: 9 },
    { header: 'Balls', key: 'ps_balls', width: 9 },
    { header: '4s', key: 'ps_fours', width: 7 },
    { header: '6s', key: 'ps_sixes', width: 7 },
    { header: 'Strike Rate', key: 'ps_sr', width: 12, numFmt: '0.00' },
    { header: 'Outs', key: 'ps_outs', width: 7 },
    { header: 'Wickets', key: 'ps_wickets', width: 9 },
    { header: 'Overs Bowled', key: 'ps_overs', width: 13 },
    { header: 'Runs Conceded', key: 'ps_rc', width: 14 },
    { header: 'Maidens', key: 'ps_maidens', width: 9 },
    { header: 'Economy', key: 'ps_econ', width: 10, numFmt: '0.00' },
    { header: 'Catches', key: 'ps_catches', width: 9 },
    { header: 'Run Outs', key: 'ps_runOuts', width: 9 },
    { header: 'Stumpings', key: 'ps_stumpings', width: 10 },
  ],
  liveScoringColumns: [
    ...BASE_LIVE_PREFIX,
    { header: 'Innings', key: 'innings', width: 13 },
    { header: 'Over.Ball', key: 'overBall', width: 11 },
    { header: 'Batting Team', key: 'teamName', width: 20 },
    { header: 'Striker', key: 'striker', width: 18 },
    { header: 'Non-Striker', key: 'nonStriker', width: 18 },
    { header: 'Bowler', key: 'bowler', width: 18 },
    { header: 'Event Type', key: 'eventType', width: 15 },
    { header: 'Extra Type', key: 'extraType', width: 13 },
    { header: 'Runs', key: 'runs', width: 8 },
    { header: 'Legal Ball', key: 'legalBall', width: 11 },
    { header: 'Wicket Type', key: 'wicketType', width: 15 },
    { header: 'Dismissed Batter', key: 'dismissedBatter', width: 18 },
    { header: 'Fielder', key: 'fielder', width: 16 },
  ],
  matchResultColumns: [
    ...BASE_RESULT_PREFIX,
    { header: 'Team A Runs', key: 'homeRuns', width: 12 },
    { header: 'Team A Wkts', key: 'homeWickets', width: 12 },
    { header: 'Team A Overs', key: 'homeOvers', width: 13 },
    { header: 'Team B Runs', key: 'awayRuns', width: 12 },
    { header: 'Team B Wkts', key: 'awayWickets', width: 12 },
    { header: 'Team B Overs', key: 'awayOvers', width: 13 },
    { header: 'Max Overs', key: 'maxOvers', width: 11 },
    { header: 'Innings State', key: 'periodText', width: 16 },
    { header: 'Result Summary', key: 'statusText', width: 32 },
    ...BASE_RESULT_SUFFIX,
  ],
  mapPlayerStats: (stat) => ({
    ps_runs: stat.runs,
    ps_balls: stat.ballsFaced,
    ps_fours: stat.fours,
    ps_sixes: stat.sixes,
    ps_sr: stat.strikeRate,
    ps_outs: stat.outs,
    ps_wickets: stat.wickets,
    ps_overs: stat.oversBowled,
    ps_rc: stat.runsConceded,
    ps_maidens: stat.maidens,
    ps_econ: stat.economyRate,
    ps_catches: stat.catches,
    ps_runOuts: stat.runOuts,
    ps_stumpings: stat.stumpings,
  }),
  mapLiveEvent: (ctx) => {
    const meta = ctx.event.metadata || {};
    const type = (ctx.event.eventType || '').toUpperCase();
    const extraType = String(meta.extraType || '').toUpperCase();
    const isLegal =
      extraType !== 'WIDE' &&
      extraType !== 'NO_BALL' &&
      (['RUN', 'FOUR', 'SIX', 'DOT', 'WICKET'].includes(type) ||
        extraType === 'BYE' ||
        extraType === 'LEG_BYE');
    const computedRuns =
      extraType === 'WIDE' || extraType === 'NO_BALL'
        ? 1 + Number(ctx.event.eventValue || 0)
        : type === 'DEDUCT_RUN'
          ? -Math.abs(Number(ctx.event.eventValue || 1))
          : Number(ctx.event.eventValue || 0);

    return {
      matchTitle: ctx.matchTitle,
      seq: ctx.event.sequenceNumber,
      eventTime: ctx.event.createdAt,
      innings: ctx.event.period,
      overBall: ctx.runningOverBall ?? '',
      teamName: ctx.resolveTeamName(ctx.event.teamId, meta),
      striker: ctx.resolvePlayerName(meta.strikerId || ctx.event.playerId),
      nonStriker: ctx.resolvePlayerName(meta.nonStrikerId || ctx.event.secondaryPlayerId),
      bowler: ctx.resolvePlayerName(meta.bowlerId) || (meta.bowler ?? ''),
      eventType: type,
      extraType,
      runs: computedRuns,
      legalBall: isLegal ? 'YES' : 'NO',
      wicketType: meta.wicketType ?? '',
      dismissedBatter: ctx.resolvePlayerName(meta.dismissedBatterId) || (meta.dismissedBatter ?? ''),
      fielder: meta.fielder ?? '',
    };
  },
  mapMatchResult: (ctx) => {
    const res = cricketStrategy.calculateScore(ctx.events, {
      homeTeamName: ctx.homeTeam?.teamName || 'Team A',
      awayTeamName: ctx.awayTeam?.teamName || 'Team B',
      homeTeamId: ctx.homeTeam?.teamId || null,
      awayTeamId: ctx.awayTeam?.teamId || null,
      maxOvers: ctx.activeState?.maxOvers || 20,
    });
    return {
      ...baseResultFields(ctx),
      homeRuns: ctx.events.length ? res.homeScore : (ctx.homeTeam?.score ?? ''),
      homeWickets: ctx.events.length ? res.homeWickets : '',
      homeOvers: ctx.events.length ? res.homeOversText : '',
      awayRuns: ctx.events.length ? res.awayScore : (ctx.awayTeam?.score ?? ''),
      awayWickets: ctx.events.length ? res.awayWickets : '',
      awayOvers: ctx.events.length ? res.awayOversText : '',
      maxOvers: ctx.activeState?.maxOvers ?? res.maxOvers ?? 20,
      periodText: ctx.events.length ? res.periodText : ctx.status,
      statusText: ctx.homeTeam?.result || ctx.awayTeam?.result || (ctx.events.length ? res.statusText : 'No scoring events'),
    };
  },
};

const FOOTBALL_PROFILE: SportExportProfile = {
  key: 'football',
  displayName: 'Football',
  aliases: ['soccer', 'futsal'],
  engineStatus: 'STRATEGY',
  engineNote: 'Uses real FootballScoringStrategy (GOAL, PENALTY, OWN_GOAL) plus persisted card/corner events.',
  playerStatColumns: [
    { header: 'Goals', key: 'ps_goals', width: 9 },
    { header: 'Assists', key: 'ps_assists', width: 9 },
    { header: 'Minutes', key: 'ps_minutes', width: 10 },
    { header: 'Clean Sheets', key: 'ps_cleanSheets', width: 13 },
    { header: 'Yellow Cards', key: 'ps_yellowCards', width: 13 },
    { header: 'Red Cards', key: 'ps_redCards', width: 11 },
  ],
  liveScoringColumns: [
    ...BASE_LIVE_PREFIX,
    { header: 'Half / Period', key: 'period', width: 15 },
    { header: 'Team', key: 'teamName', width: 20 },
    { header: 'Player', key: 'playerName', width: 20 },
    { header: 'Event Type', key: 'eventType', width: 16 },
    { header: 'Goal Delta', key: 'goalDelta', width: 11 },
    { header: 'Card', key: 'card', width: 14 },
    { header: 'Notes', key: 'notes', width: 24 },
  ],
  matchResultColumns: [
    ...BASE_RESULT_PREFIX,
    { header: 'Team A Goals', key: 'homeGoals', width: 13 },
    { header: 'Team A Penalties', key: 'homePens', width: 16 },
    { header: 'Team A Own Goals', key: 'homeOG', width: 16 },
    { header: 'Team A Yellow', key: 'homeYC', width: 14 },
    { header: 'Team A Red', key: 'homeRC', width: 12 },
    { header: 'Team A Corners', key: 'homeCorners', width: 14 },
    { header: 'Team B Goals', key: 'awayGoals', width: 13 },
    { header: 'Team B Penalties', key: 'awayPens', width: 16 },
    { header: 'Team B Own Goals', key: 'awayOG', width: 16 },
    { header: 'Team B Yellow', key: 'awayYC', width: 14 },
    { header: 'Team B Red', key: 'awayRC', width: 12 },
    { header: 'Team B Corners', key: 'awayCorners', width: 14 },
    { header: 'Result Summary', key: 'statusText', width: 26 },
    ...BASE_RESULT_SUFFIX,
  ],
  mapPlayerStats: (stat) => ({
    ps_goals: stat.goals,
    ps_assists: stat.assists,
    ps_minutes: stat.minutesPlayed,
    ps_cleanSheets: stat.cleanSheets,
    ps_yellowCards: stat.yellowCards,
    ps_redCards: stat.redCards,
  }),
  mapLiveEvent: (ctx) => {
    const type = (ctx.event.eventType || '').toUpperCase();
    return {
      matchTitle: ctx.matchTitle,
      seq: ctx.event.sequenceNumber,
      eventTime: ctx.event.createdAt,
      period: ctx.event.period,
      teamName: ctx.resolveTeamName(ctx.event.teamId, ctx.event.metadata),
      playerName: ctx.resolvePlayerName(ctx.event.playerId || ctx.event.metadata?.playerId),
      eventType: type,
      goalDelta: ['GOAL', 'PENALTY', 'OWN_GOAL'].includes(type) ? 1 : 0,
      card: type === 'YELLOW_CARD' ? 'YELLOW' : type === 'RED_CARD' ? 'RED' : '',
      notes: ctx.event.metadata?.notes ?? '',
    };
  },
  mapMatchResult: (ctx) => {
    const res = footballStrategy.calculateScore(ctx.events);
    const pens = countByType(ctx.events, ctx, ['PENALTY']);
    const og = countByType(ctx.events, ctx, ['OWN_GOAL']);
    const yc = countByType(ctx.events, ctx, ['YELLOW_CARD']);
    const rc = countByType(ctx.events, ctx, ['RED_CARD']);
    const corners = countByType(ctx.events, ctx, ['CORNER']);
    return {
      ...baseResultFields(ctx),
      homeGoals: ctx.events.length ? res.homeScore : (ctx.homeTeam?.score ?? ''),
      homePens: pens.a,
      homeOG: og.a,
      homeYC: yc.a,
      homeRC: rc.a,
      homeCorners: corners.a,
      awayGoals: ctx.events.length ? res.awayScore : (ctx.awayTeam?.score ?? ''),
      awayPens: pens.b,
      awayOG: og.b,
      awayYC: yc.b,
      awayRC: rc.b,
      awayCorners: corners.b,
      statusText: ctx.homeTeam?.result || ctx.awayTeam?.result || (ctx.events.length ? res.statusText : 'No scoring events'),
    };
  },
};

// =====================================================================
// EVENT-STATS PROFILES (BASKETBALL & KABADDI — NO DefaultSportsScoringStrategy)
// =====================================================================

const BASKETBALL_PROFILE: SportExportProfile = {
  key: 'basketball',
  displayName: 'Basketball',
  aliases: [],
  engineStatus: 'EVENT_STATS_ONLY',
  engineNote:
    'Aggregated directly from MySQL match_scoring_events (no dedicated BasketballScoringStrategy class exists; DefaultSportsScoringStrategy is NOT used).',
  playerStatColumns: [
    { header: 'Points', key: 'ps_points', width: 10 },
    { header: '3-Pointers', key: 'ps_threePt', width: 12 },
    { header: 'Free Throws', key: 'ps_ft', width: 12 },
    { header: 'Fouls', key: 'ps_fouls', width: 9 },
  ],
  liveScoringColumns: [
    ...BASE_LIVE_PREFIX,
    { header: 'Quarter / Period', key: 'period', width: 16 },
    { header: 'Team', key: 'teamName', width: 20 },
    { header: 'Player', key: 'playerName', width: 20 },
    { header: 'Event Type', key: 'eventType', width: 18 },
    { header: 'Points Value', key: 'points', width: 13 },
    { header: 'Shot Category', key: 'shotCategory', width: 16 },
    { header: 'Foul / Timeout', key: 'foulTimeout', width: 15 },
  ],
  matchResultColumns: [
    ...BASE_RESULT_PREFIX,
    { header: 'Team A Stored Score', key: 'storedA', width: 17 },
    { header: 'Team A Recorded Pts', key: 'ptsA', width: 17 },
    { header: 'Team A 3PT', key: 't3A', width: 12 },
    { header: 'Team A FT', key: 'ftA', width: 11 },
    { header: 'Team A Fouls', key: 'foulA', width: 13 },
    { header: 'Team A Timeouts', key: 'toA', width: 15 },
    { header: 'Team B Stored Score', key: 'storedB', width: 17 },
    { header: 'Team B Recorded Pts', key: 'ptsB', width: 17 },
    { header: 'Team B 3PT', key: 't3B', width: 12 },
    { header: 'Team B FT', key: 'ftB', width: 11 },
    { header: 'Team B Fouls', key: 'foulB', width: 13 },
    { header: 'Team B Timeouts', key: 'toB', width: 15 },
    ...BASE_RESULT_SUFFIX,
  ],
  mapPlayerStats: (stat) => ({
    ps_points: stat.points,
    ps_threePt: stat.threePointers,
    ps_ft: stat.freeThrows,
    ps_fouls: stat.fouls,
  }),
  mapLiveEvent: (ctx) => {
    const type = (ctx.event.eventType || '').toUpperCase();
    const val = Number(ctx.event.eventValue || 0);
    const shotCategory =
      type === 'POINT_3' || type === 'THREE_POINTER' || (type === 'SCORE' && val === 3)
        ? '3-Pointer'
        : type === 'POINT_2' || type === 'FIELD_GOAL' || (type === 'SCORE' && val === 2)
          ? '2-Point FG'
          : type === 'POINT_1' || type === 'FREE_THROW' || (type === 'SCORE' && val === 1)
            ? 'Free Throw'
            : '';
    return {
      matchTitle: ctx.matchTitle,
      seq: ctx.event.sequenceNumber,
      eventTime: ctx.event.createdAt,
      period: ctx.event.period,
      teamName: ctx.resolveTeamName(ctx.event.teamId, ctx.event.metadata),
      playerName: ctx.resolvePlayerName(ctx.event.playerId || ctx.event.metadata?.playerId),
      eventType: type,
      points: ['FOUL', 'TIMEOUT'].includes(type) ? 0 : val,
      shotCategory,
      foulTimeout: type === 'FOUL' ? 'FOUL' : type === 'TIMEOUT' ? 'TIMEOUT' : '',
    };
  },
  mapMatchResult: (ctx) => {
    const pts = sumAllPositiveScoreEvents(ctx.events, ctx, ['FOUL', 'TIMEOUT']);
    const t3 = countByType(ctx.events, ctx, ['POINT_3', 'THREE_POINTER']);
    const ft = countByType(ctx.events, ctx, ['POINT_1', 'FREE_THROW']);
    const fouls = countByType(ctx.events, ctx, ['FOUL']);
    const tos = countByType(ctx.events, ctx, ['TIMEOUT']);
    return {
      ...baseResultFields(ctx),
      storedA: ctx.homeTeam?.score ?? '',
      ptsA: pts.a,
      t3A: t3.a,
      ftA: ft.a,
      foulA: fouls.a,
      toA: tos.a,
      storedB: ctx.awayTeam?.score ?? '',
      ptsB: pts.b,
      t3B: t3.b,
      ftB: ft.b,
      foulB: fouls.b,
      toB: tos.b,
    };
  },
};

const KABADDI_PROFILE: SportExportProfile = {
  key: 'kabaddi',
  displayName: 'Kabaddi',
  aliases: [],
  engineStatus: 'EVENT_STATS_ONLY',
  engineNote:
    'Aggregated directly from MySQL match_scoring_events (no dedicated KabaddiScoringStrategy class exists; DefaultSportsScoringStrategy is NOT used).',
  playerStatColumns: [
    { header: 'Total Points', key: 'ps_points', width: 13 },
    { header: 'Touch Points', key: 'ps_touch', width: 13 },
    { header: 'Tackle Points', key: 'ps_tackle', width: 13 },
    { header: 'Bonus Points', key: 'ps_bonus', width: 13 },
  ],
  liveScoringColumns: [
    ...BASE_LIVE_PREFIX,
    { header: 'Half / Period', key: 'period', width: 14 },
    { header: 'Team', key: 'teamName', width: 20 },
    { header: 'Raider / Defender', key: 'playerName', width: 22 },
    { header: 'Event Type', key: 'eventType', width: 18 },
    { header: 'Points Value', key: 'points', width: 13 },
    { header: 'Raid / Tackle Category', key: 'category', width: 22 },
  ],
  matchResultColumns: [
    ...BASE_RESULT_PREFIX,
    { header: 'Team A Stored Score', key: 'storedA', width: 17 },
    { header: 'Team A Touch', key: 'touchA', width: 13 },
    { header: 'Team A Bonus', key: 'bonusA', width: 13 },
    { header: 'Team A Super Raid', key: 'srA', width: 16 },
    { header: 'Team A Tackle', key: 'tackleA', width: 14 },
    { header: 'Team A Super Tackle', key: 'stA', width: 18 },
    { header: 'Team A All-Out', key: 'aoA', width: 14 },
    { header: 'Team B Stored Score', key: 'storedB', width: 17 },
    { header: 'Team B Touch', key: 'touchB', width: 13 },
    { header: 'Team B Bonus', key: 'bonusB', width: 13 },
    { header: 'Team B Super Raid', key: 'srB', width: 16 },
    { header: 'Team B Tackle', key: 'tackleB', width: 14 },
    { header: 'Team B Super Tackle', key: 'stB', width: 18 },
    { header: 'Team B All-Out', key: 'aoB', width: 14 },
    ...BASE_RESULT_SUFFIX,
  ],
  mapPlayerStats: (stat) => ({
    ps_points: stat.points,
    ps_touch: stat.touchPoints,
    ps_tackle: stat.tacklePoints,
    ps_bonus: stat.bonusPoints,
  }),
  mapLiveEvent: (ctx) => {
    const type = (ctx.event.eventType || '').toUpperCase();
    const cat = ['TOUCH', 'RAID', 'BONUS', 'SUPER_RAID'].includes(type)
      ? `Raid (${type})`
      : ['TACKLE', 'SUPER_TACKLE'].includes(type)
        ? `Defense (${type})`
        : type === 'ALL_OUT'
          ? 'All-Out'
          : type;
    return {
      matchTitle: ctx.matchTitle,
      seq: ctx.event.sequenceNumber,
      eventTime: ctx.event.createdAt,
      period: ctx.event.period,
      teamName: ctx.resolveTeamName(ctx.event.teamId, ctx.event.metadata),
      playerName: ctx.resolvePlayerName(ctx.event.playerId || ctx.event.metadata?.playerId),
      eventType: type,
      points: Number(ctx.event.eventValue || 0),
      category: cat,
    };
  },
  mapMatchResult: (ctx) => {
    const touch = countByType(ctx.events, ctx, ['TOUCH', 'RAID'], 'SUM');
    const bonus = countByType(ctx.events, ctx, ['BONUS']);
    const sr = countByType(ctx.events, ctx, ['SUPER_RAID']);
    const tackle = countByType(ctx.events, ctx, ['TACKLE'], 'SUM');
    const st = countByType(ctx.events, ctx, ['SUPER_TACKLE']);
    const ao = countByType(ctx.events, ctx, ['ALL_OUT']);
    return {
      ...baseResultFields(ctx),
      storedA: ctx.homeTeam?.score ?? '',
      touchA: touch.a,
      bonusA: bonus.a,
      srA: sr.a,
      tackleA: tackle.a,
      stA: st.a,
      aoA: ao.a,
      storedB: ctx.awayTeam?.score ?? '',
      touchB: touch.b,
      bonusB: bonus.b,
      srB: sr.b,
      tackleB: tackle.b,
      stB: st.b,
      aoB: ao.b,
    };
  },
};

// =====================================================================
// ALL REMAINING 28 SEEDED SPORTS — EXPLICIT, DOMAIN-SPECIFIC PROFILES
// (Zero generic catch-all fallback, zero DefaultSportsScoringStrategy!)
// =====================================================================

const OTHER_PROFILES: SportExportProfile[] = [
  buildDisciplineProfile({
    key: 'hockey',
    displayName: 'Hockey',
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated HockeyScoringStrategy implemented in backend yet).',
    periodLabel: 'Quarter / Period',
    participantLabel: 'Player',
    eventTypesHint: 'FIELD_GOAL/PC_GOAL/STROKE/CARD/SHOOTOUT',
    valueLabel: 'Goal Value',
    metricA: { label: 'Field Goals', types: ['FIELD_GOAL'] },
    metricB: { label: 'PC Goals', types: ['PENALTY_CORNER_GOAL'] },
    metricC: { label: 'Pen. Strokes', types: ['PENALTY_STROKE'] },
    metricD: { label: 'Shootout Goals', types: ['SHOOTOUT_GOAL'] },
    playerStatMode: 'CARDS_GOALS',
  }),
  buildDisciplineProfile({
    key: 'badminton',
    displayName: 'Badminton',
    engineNote: 'Event-log export from MySQL match_scoring_events (no 21-pt/deuce/set-win rule engine implemented in backend yet).',
    periodLabel: 'Set #',
    participantLabel: 'Player / Pair',
    eventTypesHint: 'SCORE/ACE/SET_WON/FAULT',
    valueLabel: 'Rally Value',
    metricA: { label: 'Sets Won', types: ['SET_WON'] },
    metricB: { label: 'Aces', types: ['ACE'] },
    metricC: { label: 'Faults', types: ['FAULT'] },
    metricD: { label: 'Rally Points', types: ['SCORE'], mode: 'SUM' },
    playerStatMode: 'RACKET',
  }),
  buildDisciplineProfile({
    key: 'tennis',
    displayName: 'Tennis',
    engineNote: 'Event-log export from MySQL match_scoring_events (no 15/30/40/ad/tiebreak engine implemented in backend yet).',
    periodLabel: 'Set #',
    participantLabel: 'Player / Pair',
    eventTypesHint: 'SCORE/ACE/GAME_WON/SET_WON/FAULT',
    valueLabel: 'Point Value',
    metricA: { label: 'Sets Won', types: ['SET_WON'] },
    metricB: { label: 'Games Won', types: ['GAME_WON'] },
    metricC: { label: 'Aces', types: ['ACE'] },
    metricD: { label: 'Faults', types: ['FAULT'] },
    playerStatMode: 'RACKET',
  }),
  buildDisciplineProfile({
    key: 'volleyball',
    displayName: 'Volleyball',
    engineNote: 'Event-log export from MySQL match_scoring_events (no 25/15-pt set-win rule engine implemented in backend yet).',
    periodLabel: 'Set #',
    participantLabel: 'Player',
    eventTypesHint: 'SPIKE_KILL/BLOCK_POINT/ACE/SET_WON/FAULT/TIMEOUT',
    valueLabel: 'Point Value',
    metricA: { label: 'Sets Won', types: ['SET_WON'] },
    metricB: { label: 'Spike Kills', types: ['SPIKE_KILL'] },
    metricC: { label: 'Block Points', types: ['BLOCK_POINT'] },
    metricD: { label: 'Aces', types: ['ACE'] },
    playerStatMode: 'RACKET',
  }),
  buildDisciplineProfile({
    key: 'table-tennis',
    displayName: 'Table Tennis',
    aliases: ['table tennis', 'ping pong', 'ping-pong'],
    engineNote: 'Event-log export from MySQL match_scoring_events (no 11-pt/deuce/serve-rotation engine implemented in backend yet).',
    periodLabel: 'Game #',
    participantLabel: 'Player / Pair',
    eventTypesHint: 'SCORE/ACE/EDGE_BALL/GAME_WON/FAULT/TIMEOUT',
    valueLabel: 'Point Value',
    metricA: { label: 'Games Won', types: ['GAME_WON'] },
    metricB: { label: 'Aces', types: ['ACE'] },
    metricC: { label: 'Edge Balls', types: ['EDGE_BALL'] },
    metricD: { label: 'Faults', types: ['FAULT'] },
    playerStatMode: 'RACKET',
  }),
  buildDisciplineProfile({
    key: 'squash',
    displayName: 'Squash',
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated Squash rule engine implemented in backend yet).',
    periodLabel: 'Game #',
    participantLabel: 'Player',
    eventTypesHint: 'SCORE/GAME_WON/STROKE/LET/FAULT',
    valueLabel: 'Point Value',
    metricA: { label: 'Games Won', types: ['GAME_WON'] },
    metricB: { label: 'Strokes', types: ['STROKE'] },
    metricC: { label: 'Faults', types: ['FAULT'] },
    metricD: { label: 'Rally Points', types: ['SCORE'], mode: 'SUM' },
    playerStatMode: 'RACKET',
  }),
  buildDisciplineProfile({
    key: 'pickleball',
    displayName: 'Pickleball',
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated Pickleball rule engine implemented in backend yet).',
    periodLabel: 'Game #',
    participantLabel: 'Player / Pair',
    eventTypesHint: 'SCORE/ACE/GAME_WON/SIDE_OUT/FAULT',
    valueLabel: 'Point Value',
    metricA: { label: 'Games Won', types: ['GAME_WON'] },
    metricB: { label: 'Aces', types: ['ACE'] },
    metricC: { label: 'Faults', types: ['FAULT'] },
    metricD: { label: 'Points', types: ['SCORE'], mode: 'SUM' },
    playerStatMode: 'RACKET',
  }),
  buildDisciplineProfile({
    key: 'padel',
    displayName: 'Padel',
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated Padel golden-point/set engine implemented in backend yet).',
    periodLabel: 'Set #',
    participantLabel: 'Pair / Player',
    eventTypesHint: 'SCORE/ACE/GAME_WON/SET_WON/FAULT',
    valueLabel: 'Point Value',
    metricA: { label: 'Sets Won', types: ['SET_WON'] },
    metricB: { label: 'Games Won', types: ['GAME_WON'] },
    metricC: { label: 'Aces', types: ['ACE'] },
    metricD: { label: 'Faults', types: ['FAULT'] },
    playerStatMode: 'RACKET',
  }),
  buildDisciplineProfile({
    key: 'boxing',
    displayName: 'Boxing',
    engineNote: 'Event-log export from MySQL match_scoring_events (no 10-point-must/KO/TKO engine implemented in backend yet).',
    periodLabel: 'Round #',
    participantLabel: 'Boxer',
    eventTypesHint: 'STRIKE/KNOCKDOWN/WARNING/DEDUCT',
    valueLabel: 'Judge / Strike Val',
    metricA: { label: 'Strikes', types: ['STRIKE'] },
    metricB: { label: 'Knockdowns', types: ['KNOCKDOWN'] },
    metricC: { label: 'Deductions', types: ['DEDUCT'] },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'mma',
    displayName: 'MMA',
    engineNote: 'Event-log export from MySQL match_scoring_events (no round-card/KO/submission engine implemented in backend yet).',
    periodLabel: 'Round #',
    participantLabel: 'Fighter',
    eventTypesHint: 'STRIKE/KICK_STRIKE/TAKEDOWN/REVERSAL/KNOCKDOWN',
    valueLabel: 'Event Value',
    metricA: { label: 'Strikes', types: ['STRIKE', 'KICK_STRIKE'] },
    metricB: { label: 'Takedowns', types: ['TAKEDOWN'] },
    metricC: { label: 'Reversals', types: ['REVERSAL'] },
    metricD: { label: 'Knockdowns', types: ['KNOCKDOWN'] },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'wrestling',
    displayName: 'Wrestling',
    engineNote: 'Event-log export from MySQL match_scoring_events (no pin/tech-fall engine implemented in backend yet).',
    periodLabel: 'Period #',
    participantLabel: 'Wrestler',
    eventTypesHint: 'TAKEDOWN/REVERSAL/ESCAPE/FALL',
    valueLabel: 'Points Value',
    metricA: { label: 'Takedowns', types: ['TAKEDOWN'] },
    metricB: { label: 'Reversals', types: ['REVERSAL'] },
    metricC: { label: 'Escapes', types: ['ESCAPE'] },
    metricD: { label: 'Recorded Pts', types: ['TAKEDOWN', 'REVERSAL', 'ESCAPE', 'SCORE'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'esports',
    displayName: 'Esports',
    aliases: ['gaming', 'bgmi', 'valorant', 'fifa'],
    engineNote: 'Event-log export from MySQL match_scoring_events (no map/round/placement rule engine implemented in backend yet).',
    periodLabel: 'Map / Lobby',
    participantLabel: 'Player / Roster',
    eventTypesHint: 'MAP_WON/ROUND_WON/KILL_FRAG/OBJECTIVE/PLACEMENT_POINT',
    valueLabel: 'Score Value',
    metricA: { label: 'Maps Won', types: ['MAP_WON'] },
    metricB: { label: 'Rounds Won', types: ['ROUND_WON'] },
    metricC: { label: 'Kills / Frags', types: ['KILL_FRAG'], mode: 'SUM' },
    metricD: { label: 'Placement Pts', types: ['PLACEMENT_POINT'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'kho-kho',
    displayName: 'Kho-Kho',
    aliases: ['kho kho'],
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated Kho-Kho innings/turn rule engine implemented in backend yet).',
    periodLabel: 'Innings / Turn',
    participantLabel: 'Chaser / Runner',
    eventTypesHint: 'DEFENDER_OUT/SCORE/FOUL',
    valueLabel: 'Points Value',
    metricA: { label: 'Defenders Out', types: ['DEFENDER_OUT'] },
    metricB: { label: 'Fouls', types: ['FOUL'] },
    metricC: { label: 'Recorded Pts', types: ['SCORE'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'handball',
    displayName: 'Handball',
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated Handball rule engine implemented in backend yet).',
    periodLabel: 'Half / Period',
    participantLabel: 'Player',
    eventTypesHint: 'GOAL/PENALTY_7M/SUSPENSION_2M/CARD',
    valueLabel: 'Goal Value',
    metricA: { label: 'Goals', types: ['GOAL'] },
    metricB: { label: '7m Penalties', types: ['PENALTY_7M', 'PENALTY'] },
    metricC: { label: '2-Min Susp.', types: ['SUSPENSION_2M'] },
    metricD: { label: 'Cards', types: ['YELLOW_CARD', 'RED_CARD'] },
    playerStatMode: 'CARDS_GOALS',
  }),
  buildDisciplineProfile({
    key: 'rugby',
    displayName: 'Rugby',
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated Rugby try/conversion rule engine implemented in backend yet).',
    periodLabel: 'Half / Period',
    participantLabel: 'Player',
    eventTypesHint: 'TRY/CONVERSION/PENALTY_GOAL/DROP_GOAL',
    valueLabel: 'Points Value',
    metricA: { label: 'Tries', types: ['TRY'] },
    metricB: { label: 'Conversions', types: ['CONVERSION'] },
    metricC: { label: 'Penalty Goals', types: ['PENALTY_GOAL'] },
    metricD: { label: 'Drop Goals', types: ['DROP_GOAL'] },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'snooker',
    displayName: 'Snooker',
    aliases: ['billiards', 'pool'],
    engineNote: 'Event-log export from MySQL match_scoring_events (no dedicated Snooker frame/break engine implemented in backend yet).',
    periodLabel: 'Frame #',
    participantLabel: 'Player',
    eventTypesHint: 'FRAME_WON/POT/BREAK/FOUL',
    valueLabel: 'Break / Pot Pts',
    metricA: { label: 'Frames Won', types: ['FRAME_WON'] },
    metricB: { label: 'Fouls', types: ['FOUL'] },
    metricC: { label: 'Recorded Pts', types: ['POT', 'BREAK', 'SCORE'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'golf',
    displayName: 'Golf',
    engineNote: 'Event-log export from MySQL match_scoring_events (no par/stroke-play/leaderboard engine implemented in backend yet).',
    periodLabel: 'Hole #',
    participantLabel: 'Golfer',
    eventTypesHint: 'STROKE/BIRDIE/EAGLE/PENALTY',
    valueLabel: 'Strokes / Par Rel.',
    metricA: { label: 'Strokes', types: ['STROKE', 'SCORE'], mode: 'SUM' },
    metricB: { label: 'Birdies', types: ['BIRDIE'] },
    metricC: { label: 'Penalties', types: ['PENALTY'] },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'chess',
    displayName: 'Chess',
    engineNote: 'Event-log export from MySQL match_scoring_events (no PGN/clock/1-0/0-1/draw rule engine implemented in backend yet).',
    periodLabel: 'Game / Round',
    participantLabel: 'Player',
    eventTypesHint: 'WIN/DRAW/LOSS/RESIGNATION',
    valueLabel: 'Game Pts',
    metricA: { label: 'Wins', types: ['WIN'] },
    metricB: { label: 'Draws', types: ['DRAW'] },
    metricC: { label: 'Recorded Pts', types: ['WIN', 'DRAW', 'SCORE'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'swimming',
    displayName: 'Swimming',
    engineNote: 'Event-log export from MySQL match_scoring_events (no lane/heat/timing engine implemented in backend yet).',
    periodLabel: 'Heat / Lap',
    participantLabel: 'Swimmer',
    eventTypesHint: 'SPLIT_TIME/FINISH_TIME/FALSE_START/DQ',
    valueLabel: 'Time (sec)',
    metricA: { label: 'Finishes', types: ['FINISH_TIME'] },
    metricB: { label: 'False Starts', types: ['FALSE_START'] },
    metricC: { label: 'DQs', types: ['DQ'] },
    playerStatMode: 'NONE',
  }),
  buildDisciplineProfile({
    key: 'athletics',
    displayName: 'Athletics',
    engineNote: 'Event-log export from MySQL match_scoring_events (no track-time/field-distance engine implemented in backend yet).',
    periodLabel: 'Heat / Attempt',
    participantLabel: 'Athlete',
    eventTypesHint: 'FINISH_TIME/MARK/FOUL/DQ',
    valueLabel: 'Time / Distance',
    metricA: { label: 'Finishes / Marks', types: ['FINISH_TIME', 'MARK'] },
    metricB: { label: 'Fouls', types: ['FOUL'] },
    metricC: { label: 'DQs', types: ['DQ'] },
    playerStatMode: 'NONE',
  }),
  buildDisciplineProfile({
    key: 'cycling',
    displayName: 'Cycling',
    engineNote: 'Event-log export from MySQL match_scoring_events (no stage/lap/timing engine implemented in backend yet).',
    periodLabel: 'Stage / Lap',
    participantLabel: 'Rider',
    eventTypesHint: 'LAP_TIME/FINISH_TIME/SPRINT_PTS/PENALTY',
    valueLabel: 'Time / Pts',
    metricA: { label: 'Laps Logged', types: ['LAP_TIME'] },
    metricB: { label: 'Sprint Pts', types: ['SPRINT_PTS'], mode: 'SUM' },
    metricC: { label: 'Penalties', types: ['PENALTY'] },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'skating',
    displayName: 'Skating',
    engineNote: 'Event-log export from MySQL match_scoring_events (no heat/lap/timing engine implemented in backend yet).',
    periodLabel: 'Heat / Lap',
    participantLabel: 'Skater',
    eventTypesHint: 'LAP_TIME/FINISH_TIME/FALL/PENALTY',
    valueLabel: 'Time (sec)',
    metricA: { label: 'Finishes', types: ['FINISH_TIME'] },
    metricB: { label: 'Falls', types: ['FALL'] },
    metricC: { label: 'Penalties', types: ['PENALTY'] },
    playerStatMode: 'NONE',
  }),
  buildDisciplineProfile({
    key: 'archery',
    displayName: 'Archery',
    engineNote: 'Event-log export from MySQL match_scoring_events (no end/arrow/10s-Xs engine implemented in backend yet).',
    periodLabel: 'End #',
    participantLabel: 'Archer',
    eventTypesHint: 'ARROW/TEN/X_RING/MISS',
    valueLabel: 'Ring Score',
    metricA: { label: 'Arrows Logged', types: ['ARROW', 'TEN', 'X_RING', 'MISS'] },
    metricB: { label: '10s / Xs', types: ['TEN', 'X_RING'] },
    metricC: { label: 'Total Ring Score', types: ['ARROW', 'TEN', 'X_RING', 'SCORE'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'shooting',
    displayName: 'Shooting',
    engineNote: 'Event-log export from MySQL match_scoring_events (no series/decimal-ring engine implemented in backend yet).',
    periodLabel: 'Series #',
    participantLabel: 'Shooter',
    eventTypesHint: 'SHOT/INNER_TEN/PENALTY',
    valueLabel: 'Ring Value',
    metricA: { label: 'Shots Logged', types: ['SHOT', 'INNER_TEN'] },
    metricB: { label: 'Inner 10s', types: ['INNER_TEN'] },
    metricC: { label: 'Total Score', types: ['SHOT', 'INNER_TEN', 'SCORE'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'gymnastics',
    displayName: 'Gymnastics',
    engineNote: 'Event-log export from MySQL match_scoring_events (no D/E judge scoring engine implemented in backend yet).',
    periodLabel: 'Apparatus / Rot.',
    participantLabel: 'Gymnast',
    eventTypesHint: 'D_SCORE/E_SCORE/DEDUCTION',
    valueLabel: 'Judge Score',
    metricA: { label: 'D-Score Total', types: ['D_SCORE'], mode: 'SUM' },
    metricB: { label: 'E-Score Total', types: ['E_SCORE'], mode: 'SUM' },
    metricC: { label: 'Deductions', types: ['DEDUCTION'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'fitness',
    displayName: 'Fitness',
    engineNote: 'Event-log export from MySQL match_scoring_events (no WOD/rep/time-cap engine implemented in backend yet).',
    periodLabel: 'Round / WOD',
    participantLabel: 'Athlete',
    eventTypesHint: 'REP/WEIGHT/TIME/ROUND_COMPLETE',
    valueLabel: 'Reps / Load / Sec',
    metricA: { label: 'Rounds Done', types: ['ROUND_COMPLETE'] },
    metricB: { label: 'Total Reps', types: ['REP'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'yoga',
    displayName: 'Yoga',
    engineNote: 'Event-log export from MySQL match_scoring_events (no posture/judge scoring engine implemented in backend yet).',
    periodLabel: 'Round / Asana',
    participantLabel: 'Participant',
    eventTypesHint: 'ASANA_SCORE/HOLD_BONUS/DEDUCTION',
    valueLabel: 'Judge Points',
    metricA: { label: 'Asana Scores', types: ['ASANA_SCORE'], mode: 'SUM' },
    metricB: { label: 'Deductions', types: ['DEDUCTION'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
  buildDisciplineProfile({
    key: 'multi-sport',
    displayName: 'Multi-Sport',
    aliases: ['multi sport', 'multisport'],
    engineNote: 'Event-log export from MySQL match_scoring_events across multiple disciplines (no unified scoring engine implemented in backend yet).',
    periodLabel: 'Segment / Period',
    participantLabel: 'Participant',
    eventTypesHint: 'SEGMENT_WIN/DISCIPLINE_SCORE/PENALTY',
    valueLabel: 'Segment Value',
    metricA: { label: 'Segment Wins', types: ['SEGMENT_WIN'] },
    metricB: { label: 'Penalties', types: ['PENALTY'] },
    metricC: { label: 'Logged Values', types: ['DISCIPLINE_SCORE', 'SCORE'], mode: 'SUM' },
    playerStatMode: 'POINTS',
  }),
];

export const ALL_SPORT_EXPORT_PROFILES: SportExportProfile[] = [
  CRICKET_PROFILE,
  FOOTBALL_PROFILE,
  BASKETBALL_PROFILE,
  KABADDI_PROFILE,
  ...OTHER_PROFILES,
];

function normalizeKey(raw: string): string {
  return raw.trim().toLowerCase().replace(/\s+/g, '-');
}

export function resolveSportExportProfile(rawNameOrSlug: string): SportExportProfile {
  if (!rawNameOrSlug || !rawNameOrSlug.trim()) {
    throw new BadRequestException('Sport identifier is required for sport-specific Excel export');
  }
  const normalized = normalizeKey(rawNameOrSlug);
  const lower = rawNameOrSlug.trim().toLowerCase();

  for (const profile of ALL_SPORT_EXPORT_PROFILES) {
    if (
      profile.key === normalized ||
      profile.displayName.toLowerCase() === lower ||
      profile.aliases.some((a) => a === lower || normalizeKey(a) === normalized)
    ) {
      return profile;
    }
  }

  throw new BadRequestException(
    `No sport-specific export profile found for '${rawNameOrSlug}'. Refusing to fall back to generic scoring.`,
  );
}

export function createEmptyAggregatedStat(): AggregatedPlayerStat {
  return {
    runs: 0,
    ballsFaced: 0,
    fours: 0,
    sixes: 0,
    strikeRate: 0,
    outs: 0,
    wickets: 0,
    oversBowled: '0.0',
    runsConceded: 0,
    maidens: 0,
    economyRate: 0,
    catches: 0,
    runOuts: 0,
    stumpings: 0,
    goals: 0,
    assists: 0,
    minutesPlayed: 0,
    cleanSheets: 0,
    yellowCards: 0,
    redCards: 0,
    points: 0,
    setsWon: 0,
    setsLost: 0,
    gamesWon: 0,
    gamesLost: 0,
    touchPoints: 0,
    tacklePoints: 0,
    bonusPoints: 0,
    threePointers: 0,
    freeThrows: 0,
    fouls: 0,
    matchesRecorded: 0,
  };
}
