import { ISportScoringStrategy, ScoringResult } from './sport-scoring.interface';

const NON_SCORING_EVENTS = new Set([
  'FOUL',
  'FAULT',
  'WARNING',
  'TIMEOUT',
  'CARD',
  'GREEN_CARD',
  'YELLOW_CARD',
  'RED_CARD',
  'CORNER',
  'PENALTY_CORNER_EARNED',
  'SUBSTITUTION',
  'SUB',
  'PASSIVITY',
]);

function isAwayEvent(evt: any): boolean {
  const meta = evt?.metadata || {};
  return meta.teamType === 'AWAY' || meta.isAway === true;
}

function leadStatus(
  homeName: string,
  awayName: string,
  home: number,
  away: number,
  unit: string,
): string {
  if (home === away) return `Tied (${home}-${away})`;
  const leader = home > away ? homeName : awayName;
  const diff = Math.abs(home - away);
  return `${leader} leading by ${diff} ${unit}${diff === 1 ? '' : 's'}`;
}

function lastPeriod(events: any[], fallback: string): string {
  for (let i = events.length - 1; i >= 0; i--) {
    const p = events[i]?.period;
    if (p && typeof p === 'string' && p.trim().length > 0 && !p.startsWith('INNINGS_')) {
      return p.trim();
    }
  }
  return fallback;
}

/**
 * Set/Game-based racket & net sports:
 * Volleyball, Badminton, Tennis, Table Tennis, Pickleball, Squash, Padel
 */
export class SetBasedScoringStrategy implements ISportScoringStrategy {
  constructor(
    private readonly sportLabel: string,
    private readonly unitLabel: 'Set' | 'Game',
    private readonly targetPoints: number,
    private readonly winByTwo = true,
  ) {}

  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homePoints = 0;
    let awayPoints = 0;
    let homeSets = 0;
    let awaySets = 0;
    let currentHomePts = 0;
    let currentAwayPts = 0;
    let homeFaults = 0;
    let awayFaults = 0;
    let homeAces = 0;
    let awayAces = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue !== undefined ? Number(evt.eventValue) : 1;
      const away = isAwayEvent(evt);

      if (type === 'SET_WON' || type === 'GAME_WON') {
        if (away) awaySets += 1;
        else homeSets += 1;
        currentHomePts = 0;
        currentAwayPts = 0;
        continue;
      }

      if (type === 'DEDUCT' || type === 'MINUS') {
        if (away) {
          awayPoints = Math.max(0, awayPoints - val);
          currentAwayPts = Math.max(0, currentAwayPts - val);
        } else {
          homePoints = Math.max(0, homePoints - val);
          currentHomePts = Math.max(0, currentHomePts - val);
        }
        continue;
      }

      if (type === 'FAULT') {
        if (away) awayFaults += 1;
        else homeFaults += 1;
        continue;
      }

      if (NON_SCORING_EVENTS.has(type)) continue;

      if (type === 'ACE') {
        if (away) awayAces += 1;
        else homeAces += 1;
      }

      const inc = val > 0 ? val : 1;
      if (away) {
        awayPoints += inc;
        currentAwayPts += inc;
      } else {
        homePoints += inc;
        currentHomePts += inc;
      }
    }

    const period = lastPeriod(active, `${this.unitLabel} 1`);
    const isDeuce =
      this.winByTwo &&
      currentHomePts >= this.targetPoints - 1 &&
      currentHomePts === currentAwayPts;

    const statusText = isDeuce
      ? `Deuce (${currentHomePts}-${currentAwayPts})`
      : homeSets > 0 || awaySets > 0
        ? `${this.unitLabel}s ${homeSets}-${awaySets} · ${leadStatus(homeName, awayName, homePoints, awayPoints, 'pt')}`
        : leadStatus(homeName, awayName, homePoints, awayPoints, 'pt');

    return {
      homeScore: homePoints,
      awayScore: awayPoints,
      homeWickets: homeSets,
      awayWickets: awaySets,
      homeOversText: `${homeSets} ${this.unitLabel}${homeSets === 1 ? '' : 's'}`,
      awayOversText: `${awaySets} ${this.unitLabel}${awaySets === 1 ? '' : 's'}`,
      periodText:
        homeSets > 0 || awaySets > 0
          ? `${period} · ${this.unitLabel}s ${homeSets}-${awaySets}`
          : period,
      statusText,
      stateData: {
        sport: this.sportLabel,
        unitLabel: this.unitLabel,
        homeSetsWon: homeSets,
        awaySetsWon: awaySets,
        currentHomePts,
        currentAwayPts,
        homeAces,
        awayAces,
        homeFaults,
        awayFaults,
        isDeuce,
      },
    };
  }
}

/**
 * Period/Goal/Point team sports:
 * Field Hockey, Basketball, Handball, Rugby, Kho-Kho
 */
export class PeriodTeamGoalScoringStrategy implements ISportScoringStrategy {
  constructor(
    private readonly sportLabel: string,
    private readonly defaultPeriod: string,
    private readonly scoreUnit: string,
  ) {}

  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeScore = 0;
    let awayScore = 0;
    let homeFouls = 0;
    let awayFouls = 0;
    let homeCards = 0;
    let awayCards = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const rawVal = evt.eventValue !== undefined ? Number(evt.eventValue) : 1;
      const away = isAwayEvent(evt);

      if (type === 'DEDUCT' || type === 'MINUS') {
        const d = rawVal > 0 ? rawVal : 1;
        if (away) awayScore = Math.max(0, awayScore - d);
        else homeScore = Math.max(0, homeScore - d);
        continue;
      }

      if (type === 'OWN_GOAL') {
        const inc = rawVal > 0 ? rawVal : 1;
        if (away) homeScore += inc;
        else awayScore += inc;
        continue;
      }

      if (type === 'FOUL') {
        if (away) awayFouls += 1;
        else homeFouls += 1;
        continue;
      }

      if (
        type === 'GREEN_CARD' ||
        type === 'YELLOW_CARD' ||
        type === 'RED_CARD' ||
        type === 'CARD'
      ) {
        if (away) awayCards += 1;
        else homeCards += 1;
        continue;
      }

      if (NON_SCORING_EVENTS.has(type)) continue;

      let inc = rawVal > 0 ? rawVal : 1;
      if (type === 'POINT_1' || type === 'FREE_THROW') inc = 1;
      else if (type === 'POINT_2') inc = 2;
      else if (type === 'POINT_3' || type === 'THREE_POINTER') inc = 3;
      else if (type === 'TRY') inc = rawVal > 0 ? rawVal : 5;
      else if (type === 'DROP') inc = rawVal > 0 ? rawVal : 3;

      if (away) awayScore += inc;
      else homeScore += inc;
    }

    return {
      homeScore,
      awayScore,
      homeWickets: 0,
      awayWickets: 0,
      homeOversText: '0.0',
      awayOversText: '0.0',
      periodText: lastPeriod(active, this.defaultPeriod),
      statusText: leadStatus(homeName, awayName, homeScore, awayScore, this.scoreUnit),
      stateData: {
        sport: this.sportLabel,
        homeFouls,
        awayFouls,
        homeCards,
        awayCards,
      },
    };
  }
}

/**
 * Kabaddi: tracks Raid, Bonus, Super Raid (+3), Tackle, Super Tackle (+2), All-Out (+2).
 */
export class KabaddiScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeScore = 0;
    let awayScore = 0;
    let homeRaidPts = 0;
    let awayRaidPts = 0;
    let homeTacklePts = 0;
    let awayTacklePts = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue !== undefined ? Number(evt.eventValue) : 1;
      const away = isAwayEvent(evt);

      if (type === 'DEDUCT' || type === 'MINUS') {
        const d = val > 0 ? val : 1;
        if (away) awayScore = Math.max(0, awayScore - d);
        else homeScore = Math.max(0, homeScore - d);
        continue;
      }

      if (NON_SCORING_EVENTS.has(type)) continue;

      let inc = val > 0 ? val : 1;
      if (type === 'SUPER_RAID') inc = 3;
      else if (type === 'SUPER_TACKLE') inc = 2;

      if (type === 'TOUCH' || type === 'BONUS' || type === 'RAID' || type === 'SUPER_RAID') {
        if (away) awayRaidPts += inc;
        else homeRaidPts += inc;
      } else if (type === 'TACKLE' || type === 'SUPER_TACKLE') {
        if (away) awayTacklePts += inc;
        else homeTacklePts += inc;
      }

      if (away) awayScore += inc;
      else homeScore += inc;
    }

    return {
      homeScore,
      awayScore,
      homeWickets: 0,
      awayWickets: 0,
      homeOversText: '0.0',
      awayOversText: '0.0',
      periodText: lastPeriod(active, '1st Half'),
      statusText: leadStatus(homeName, awayName, homeScore, awayScore, 'pt'),
      stateData: {
        sport: 'Kabaddi',
        homeRaidPts,
        awayRaidPts,
        homeTacklePts,
        awayTacklePts,
      },
    };
  }
}

/**
 * Combat Sports: Boxing, MMA / Martial Arts, Wrestling.
 */
export class CombatScoringStrategy implements ISportScoringStrategy {
  constructor(
    private readonly sportLabel: string,
    private readonly defaultPeriod: string,
  ) {}

  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeScore = 0;
    let awayScore = 0;
    let homeKnockdowns = 0;
    let awayKnockdowns = 0;
    let homeTakedowns = 0;
    let awayTakedowns = 0;
    let homeFouls = 0;
    let awayFouls = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue !== undefined ? Number(evt.eventValue) : 1;
      const away = isAwayEvent(evt);

      if (type === 'DEDUCT' || type === 'MINUS') {
        const d = val > 0 ? val : 1;
        if (away) awayScore = Math.max(0, awayScore - d);
        else homeScore = Math.max(0, homeScore - d);
        continue;
      }

      if (type === 'FOUL' || type === 'WARNING') {
        if (away) awayFouls += 1;
        else homeFouls += 1;
        continue;
      }

      if (NON_SCORING_EVENTS.has(type)) continue;

      if (type === 'KNOCKDOWN') {
        if (away) awayKnockdowns += 1;
        else homeKnockdowns += 1;
      } else if (type === 'TAKEDOWN') {
        if (away) awayTakedowns += 1;
        else homeTakedowns += 1;
      }

      const inc = val > 0 ? val : 1;
      if (away) awayScore += inc;
      else homeScore += inc;
    }

    return {
      homeScore,
      awayScore,
      homeWickets: 0,
      awayWickets: 0,
      homeOversText: '0.0',
      awayOversText: '0.0',
      periodText: lastPeriod(active, this.defaultPeriod),
      statusText: leadStatus(homeName, awayName, homeScore, awayScore, 'pt'),
      stateData: {
        sport: this.sportLabel,
        homeKnockdowns,
        awayKnockdowns,
        homeTakedowns,
        awayTakedowns,
        homeFouls,
        awayFouls,
      },
    };
  }
}

/**
 * Esports & Gaming: tracks Maps won, Rounds won, Kills/Frags, Objectives, Placement.
 */
export class EsportsScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeScore = 0;
    let awayScore = 0;
    let homeMaps = 0;
    let awayMaps = 0;
    let homeKills = 0;
    let awayKills = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue !== undefined ? Number(evt.eventValue) : 1;
      const away = isAwayEvent(evt);

      if (type === 'DEDUCT' || type === 'MINUS') {
        const d = val > 0 ? val : 1;
        if (away) awayScore = Math.max(0, awayScore - d);
        else homeScore = Math.max(0, homeScore - d);
        continue;
      }

      if (type === 'MAP_WON') {
        if (away) awayMaps += 1;
        else homeMaps += 1;
        continue;
      }

      if (NON_SCORING_EVENTS.has(type)) continue;

      if (type === 'KILL_FRAG') {
        if (away) awayKills += val > 0 ? val : 1;
        else homeKills += val > 0 ? val : 1;
      }

      const inc = val > 0 ? val : 1;
      if (away) awayScore += inc;
      else homeScore += inc;
    }

    const period = lastPeriod(active, 'Map 1');
    return {
      homeScore,
      awayScore,
      homeWickets: homeMaps,
      awayWickets: awayMaps,
      homeOversText: `${homeMaps} Map${homeMaps === 1 ? '' : 's'}`,
      awayOversText: `${awayMaps} Map${awayMaps === 1 ? '' : 's'}`,
      periodText: homeMaps > 0 || awayMaps > 0 ? `${period} · Maps ${homeMaps}-${awayMaps}` : period,
      statusText:
        homeMaps > 0 || awayMaps > 0
          ? `Maps ${homeMaps}-${awayMaps} · ${leadStatus(homeName, awayName, homeScore, awayScore, 'pt')}`
          : leadStatus(homeName, awayName, homeScore, awayScore, 'pt'),
      stateData: {
        sport: 'Esports',
        homeMapsWon: homeMaps,
        awayMapsWon: awayMaps,
        homeKills,
        awayKills,
      },
    };
  }
}

/**
 * Target, Frame, Race, Precision, & Judging sports:
 * Archery, Shooting, Golf, Billiard/Snooker, Swimming, Athletics, Cycling, Skating,
 * Motor Sport, Chess, Fitness/Crossfit, Yoga/Wellness.
 */
export class TargetFrameRaceScoringStrategy implements ISportScoringStrategy {
  constructor(
    private readonly sportLabel: string,
    private readonly defaultPeriod: string,
    private readonly scoreUnit = 'pt',
  ) {}

  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeScore = 0;
    let awayScore = 0;
    let homeWins = 0;
    let awayWins = 0;
    let homePenalties = 0;
    let awayPenalties = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue !== undefined ? Number(evt.eventValue) : 1;
      const away = isAwayEvent(evt);

      if (type === 'DEDUCT' || type === 'MINUS') {
        const d = val > 0 ? val : 1;
        if (away) awayScore = Math.max(0, awayScore - d);
        else homeScore = Math.max(0, homeScore - d);
        continue;
      }

      if (type === 'GAME_WON' || type === 'FRAME_WON' || type === 'ROUND_WON') {
        if (away) awayWins += 1;
        else homeWins += 1;
      }

      if (type === 'FOUL' || type === 'FAULT' || type === 'WARNING') {
        if (away) awayPenalties += 1;
        else homePenalties += 1;
        continue;
      }

      if (NON_SCORING_EVENTS.has(type)) continue;

      const inc = val > 0 ? val : 1;
      if (away) awayScore += inc;
      else homeScore += inc;
    }

    return {
      homeScore,
      awayScore,
      homeWickets: homeWins,
      awayWickets: awayWins,
      homeOversText: '0.0',
      awayOversText: '0.0',
      periodText: lastPeriod(active, this.defaultPeriod),
      statusText: leadStatus(homeName, awayName, homeScore, awayScore, this.scoreUnit),
      stateData: {
        sport: this.sportLabel,
        homeWins,
        awayWins,
        homePenalties,
        awayPenalties,
      },
    };
  }
}
