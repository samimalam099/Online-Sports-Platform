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


/**
 * Timed race sports (Swimming, Athletics, Cycling, Skating):
 * Lower positive finish/lap time wins; DQ excludes a participant from winning.
 */
export class TimedLowerWinsScoringStrategy implements ISportScoringStrategy {
  constructor(
    private readonly sportLabel: string,
    private readonly defaultPeriod: string,
  ) {}

  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeTime = 0;
    let awayTime = 0;
    let homeHasTime = false;
    let awayHasTime = false;
    let homeBestMark = 0;
    let awayBestMark = 0;
    let homeDQ = false;
    let awayDQ = false;
    let homePenalties = 0;
    let awayPenalties = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = Number(evt.eventValue ?? 0);
      const away = isAwayEvent(evt);

      if (type === 'DQ') {
        if (away) awayDQ = true;
        else homeDQ = true;
      } else if (type === 'FALSE_START' || type === 'FALL' || type === 'PENALTY' || type === 'FOUL') {
        if (away) awayPenalties += 1;
        else homePenalties += 1;
      } else if (type === 'FINISH_TIME' || type === 'LAP_TIME' || type === 'SPLIT_TIME') {
        if (val > 0) {
          if (away) {
            awayTime += val;
            awayHasTime = true;
          } else {
            homeTime += val;
            homeHasTime = true;
          }
        }
      } else if (type === 'MARK' && val > 0) {
        if (away) awayBestMark = Math.max(awayBestMark, val);
        else homeBestMark = Math.max(homeBestMark, val);
      }
    }

    const useTime = homeHasTime || awayHasTime;
    const homeScore = Number((useTime ? homeTime : homeBestMark).toFixed(3));
    const awayScore = Number((useTime ? awayTime : awayBestMark).toFixed(3));

    let statusText = 'No timing records';
    if (homeDQ && !awayDQ) statusText = `${awayName} wins (opponent DQ)`;
    else if (awayDQ && !homeDQ) statusText = `${homeName} wins (opponent DQ)`;
    else if (homeHasTime && awayHasTime) {
      statusText =
        homeTime === awayTime
          ? `Dead heat (${homeScore}s)`
          : `${homeTime < awayTime ? homeName : awayName} leads (${homeScore}s vs ${awayScore}s)`;
    } else if (homeBestMark > 0 || awayBestMark > 0) {
      statusText = leadStatus(homeName, awayName, homeBestMark, awayBestMark, 'm');
    }

    return {
      homeScore,
      awayScore,
      homeWickets: homeDQ ? 1 : 0,
      awayWickets: awayDQ ? 1 : 0,
      homeOversText: useTime ? `${homeScore}s` : `${homeScore}`,
      awayOversText: useTime ? `${awayScore}s` : `${awayScore}`,
      periodText: lastPeriod(active, this.defaultPeriod),
      statusText,
      stateData: {
        sport: this.sportLabel,
        lowerIsBetter: useTime,
        homeDQ,
        awayDQ,
        homePenalties,
        awayPenalties,
      },
    };
  }
}

/**
 * Precision target sports (Archery, Shooting):
 * Supports decimal ring scores and X / Inner-10 tie-breakers.
 */
export class PrecisionRingScoringStrategy implements ISportScoringStrategy {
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
    let homeTens = 0;
    let awayTens = 0;
    let homeMisses = 0;
    let awayMisses = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = Number(evt.eventValue ?? 0);
      const away = isAwayEvent(evt);

      if (type === 'MISS') {
        if (away) awayMisses += 1;
        else homeMisses += 1;
        continue;
      }
      if (type === 'PENALTY' || type === 'DEDUCT') {
        const d = Math.abs(val || 1);
        if (away) awayScore = Math.max(0, awayScore - d);
        else homeScore = Math.max(0, homeScore - d);
        continue;
      }
      if (type === 'TEN' || type === 'X_RING' || type === 'INNER_TEN') {
        if (away) {
          awayTens += 1;
          awayScore += val > 0 ? val : 10;
        } else {
          homeTens += 1;
          homeScore += val > 0 ? val : 10;
        }
      } else if (type === 'ARROW' || type === 'SHOT' || type === 'SCORE') {
        if (away) awayScore += val;
        else homeScore += val;
      }
    }

    homeScore = Number(homeScore.toFixed(1));
    awayScore = Number(awayScore.toFixed(1));
    let statusText = leadStatus(homeName, awayName, homeScore, awayScore, 'pt');
    if (homeScore === awayScore && homeTens !== awayTens) {
      statusText = `${homeTens > awayTens ? homeName : awayName} leads on Xs/10s (${homeTens}-${awayTens})`;
    }

    return {
      homeScore,
      awayScore,
      homeWickets: homeTens,
      awayWickets: awayTens,
      homeOversText: `${homeTens} X/10`,
      awayOversText: `${awayTens} X/10`,
      periodText: lastPeriod(active, this.defaultPeriod),
      statusText,
      stateData: {
        sport: this.sportLabel,
        homeTens,
        awayTens,
        homeMisses,
        awayMisses,
      },
    };
  }
}

/**
 * Golf stroke-play: lower total strokes wins.
 */
export class GolfStrokePlayScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeStrokes = 0;
    let awayStrokes = 0;
    let homeBirdies = 0;
    let awayBirdies = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = Number(evt.eventValue ?? 1);
      const away = isAwayEvent(evt);
      if (type === 'BIRDIE' || type === 'EAGLE') {
        if (away) awayBirdies += 1;
        else homeBirdies += 1;
      }
      if (type === 'STROKE' || type === 'SCORE' || type === 'PENALTY') {
        if (away) awayStrokes += Math.max(0, val);
        else homeStrokes += Math.max(0, val);
      }
    }

    const statusText =
      homeStrokes === awayStrokes
        ? `Tied (${homeStrokes} strokes)`
        : `${homeStrokes < awayStrokes ? homeName : awayName} leading (${homeStrokes} vs ${awayStrokes} strokes)`;

    return {
      homeScore: homeStrokes,
      awayScore: awayStrokes,
      homeWickets: homeBirdies,
      awayWickets: awayBirdies,
      homeOversText: `${homeStrokes} str`,
      awayOversText: `${awayStrokes} str`,
      periodText: lastPeriod(active, 'Hole 1'),
      statusText,
      stateData: { sport: 'Golf', lowerIsBetter: true, homeBirdies, awayBirdies },
    };
  }
}

/**
 * Chess: WIN (+1), DRAW (+0.5 each), LOSS/RESIGNATION (+1 to opponent).
 */
export class ChessMatchScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'White';
    const awayName = snapshot?.awayTeamName || 'Black';
    const active = (events || []).filter((e) => !e.isReversed);

    let homePts = 0;
    let awayPts = 0;
    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const away = isAwayEvent(evt);
      if (type === 'WIN') {
        if (away) awayPts += 1;
        else homePts += 1;
      } else if (type === 'DRAW') {
        homePts += 0.5;
        awayPts += 0.5;
      } else if (type === 'LOSS' || type === 'RESIGNATION') {
        if (away) homePts += 1;
        else awayPts += 1;
      }
    }

    const statusText =
      homePts === awayPts
        ? `Drawn (${homePts}-${awayPts})`
        : `${homePts > awayPts ? homeName : awayName} leads (${homePts}-${awayPts})`;

    return {
      homeScore: homePts,
      awayScore: awayPts,
      homeWickets: 0,
      awayWickets: 0,
      homeOversText: `${homePts}`,
      awayOversText: `${awayPts}`,
      periodText: lastPeriod(active, 'Game 1'),
      statusText,
      stateData: { sport: 'Chess', homePts, awayPts },
    };
  }
}

/**
 * Snooker / Billiards: tracks frames won, frame points, highest break, and foul points to opponent.
 */
export class SnookerFrameScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeFrames = 0;
    let awayFrames = 0;
    let homePts = 0;
    let awayPts = 0;
    let homeHighBreak = 0;
    let awayHighBreak = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = Number(evt.eventValue ?? 0);
      const away = isAwayEvent(evt);

      if (type === 'FRAME_WON') {
        if (away) awayFrames += 1;
        else homeFrames += 1;
        homePts = 0;
        awayPts = 0;
      } else if (type === 'FOUL') {
        const foulPts = val > 0 ? val : 4;
        if (away) homePts += foulPts;
        else awayPts += foulPts;
      } else if (type === 'POT' || type === 'BREAK' || type === 'SCORE') {
        if (away) {
          awayPts += val;
          if (type === 'BREAK') awayHighBreak = Math.max(awayHighBreak, val);
        } else {
          homePts += val;
          if (type === 'BREAK') homeHighBreak = Math.max(homeHighBreak, val);
        }
      }
    }

    const statusText =
      homeFrames !== awayFrames
        ? `Frames ${homeFrames}-${awayFrames} · ${homeFrames > awayFrames ? homeName : awayName} leads`
        : `Frames ${homeFrames}-${awayFrames} · ${leadStatus(homeName, awayName, homePts, awayPts, 'pt')}`;

    return {
      homeScore: homePts,
      awayScore: awayPts,
      homeWickets: homeFrames,
      awayWickets: awayFrames,
      homeOversText: `${homeFrames} Fr`,
      awayOversText: `${awayFrames} Fr`,
      periodText: lastPeriod(active, 'Frame 1'),
      statusText,
      stateData: { sport: 'Snooker', homeFrames, awayFrames, homeHighBreak, awayHighBreak },
    };
  }
}

/**
 * Judge & multi-discipline scoring (Gymnastics D+E-Ded, Yoga Asana+Hold-Ded,
 * Fitness Rounds/Reps, Multi-Sport Segments/Scores).
 */
export class JudgeAndMultiScoringStrategy implements ISportScoringStrategy {
  constructor(
    private readonly sportLabel: string,
    private readonly defaultPeriod: string,
    private readonly mode: 'GYMNASTICS' | 'YOGA' | 'FITNESS' | 'MULTI',
  ) {}

  calculateScore(events: any[], snapshot?: any): ScoringResult {
    const homeName = snapshot?.homeTeamName || 'Home';
    const awayName = snapshot?.awayTeamName || 'Away';
    const active = (events || []).filter((e) => !e.isReversed);

    let homeScore = 0;
    let awayScore = 0;
    let homeCount = 0;
    let awayCount = 0;

    for (const evt of active) {
      const type = (evt.eventType || '').toUpperCase();
      const val = Number(evt.eventValue ?? 0);
      const away = isAwayEvent(evt);

      if (type === 'DEDUCTION' || type === 'PENALTY' || type === 'DEDUCT') {
        const d = Math.abs(val);
        if (away) awayScore = Math.max(0, awayScore - d);
        else homeScore = Math.max(0, homeScore - d);
      } else if (type === 'ROUND_COMPLETE' || type === 'SEGMENT_WIN') {
        if (away) awayCount += 1;
        else homeCount += 1;
      } else if (
        type === 'D_SCORE' ||
        type === 'E_SCORE' ||
        type === 'ASANA_SCORE' ||
        type === 'HOLD_BONUS' ||
        type === 'REP' ||
        type === 'DISCIPLINE_SCORE' ||
        type === 'SCORE'
      ) {
        if (away) awayScore += val;
        else homeScore += val;
      }
    }

    homeScore = Number(homeScore.toFixed(2));
    awayScore = Number(awayScore.toFixed(2));
    const unit = this.mode === 'FITNESS' ? 'rep' : 'pt';
    const statusText =
      (this.mode === 'FITNESS' || this.mode === 'MULTI') && homeCount !== awayCount
        ? `${homeCount > awayCount ? homeName : awayName} leads (${homeCount}-${awayCount} ${this.mode === 'FITNESS' ? 'rounds' : 'segments'})`
        : leadStatus(homeName, awayName, homeScore, awayScore, unit);

    return {
      homeScore,
      awayScore,
      homeWickets: homeCount,
      awayWickets: awayCount,
      homeOversText: `${homeCount}`,
      awayOversText: `${awayCount}`,
      periodText: lastPeriod(active, this.defaultPeriod),
      statusText,
      stateData: { sport: this.sportLabel, mode: this.mode, homeCount, awayCount },
    };
  }
}
