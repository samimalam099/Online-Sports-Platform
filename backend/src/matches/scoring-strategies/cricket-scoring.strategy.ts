import { ISportScoringStrategy, ScoringResult } from './sport-scoring.interface';

export class CricketScoringStrategy implements ISportScoringStrategy {
  public formatOvers(legalBalls: number): string {
    const overs = Math.floor(legalBalls / 6);
    const balls = legalBalls % 6;
    return `${overs}.${balls}`;
  }

  calculateScore(events: any[], currentSnapshot?: any): ScoringResult {
    const homeTeamName = (typeof currentSnapshot === 'object' && currentSnapshot?.homeTeamName) ? currentSnapshot.homeTeamName : 'Home team';
    const awayTeamName = (typeof currentSnapshot === 'object' && currentSnapshot?.awayTeamName) ? currentSnapshot.awayTeamName : 'Away team';
    const homeTeamId = (typeof currentSnapshot === 'object' && currentSnapshot?.homeTeamId) ? currentSnapshot.homeTeamId : null;
    const awayTeamId = (typeof currentSnapshot === 'object' && currentSnapshot?.awayTeamId) ? currentSnapshot.awayTeamId : null;
    const maxOvers = (typeof currentSnapshot === 'object' && currentSnapshot?.maxOvers) ? Number(currentSnapshot.maxOvers) : 20;
    const maxLegalBalls = maxOvers * 6;

    let homeRuns = 0;
    let homeWickets = 0;
    let homeLegalBalls = 0;

    let awayRuns = 0;
    let awayWickets = 0;
    let awayLegalBalls = 0;

    // Track active inning (default to home team as batting team in innings 1)
    let currentInnings = 1;

    for (const evt of events) {
      if (evt.isReversed) continue;

      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue || 0;
      const meta = evt.metadata || {};
      const extraType = (meta.extraType || '').toUpperCase();
      const period = (evt.period || 'INNINGS_1').toUpperCase();

      if (period === 'INNINGS_2') {
        currentInnings = 2;
      }

      // Determine whether this event belongs to Home or Away
      let isAway = false;
      if (evt.teamId && homeTeamId && awayTeamId) {
        isAway = (evt.teamId === awayTeamId);
      } else if (meta.teamType) {
        isAway = (meta.teamType.toUpperCase() === 'AWAY');
      } else {
        isAway = (period === 'INNINGS_2');
      }

      let runs = 0;
      let isLegalBall = false;
      let isWicket = type === 'WICKET';
      let isDeductRun = type === 'DEDUCT_RUN';
      let isDeductWicket = type === 'DEDUCT_WICKET';

      if (extraType === 'WIDE') {
        runs = 1 + val;
        isLegalBall = false;
      } else if (extraType === 'NO_BALL') {
        runs = 1 + val;
        isLegalBall = false;
      } else if (extraType === 'BYE' || extraType === 'LEG_BYE') {
        runs = val > 0 ? val : 1;
        isLegalBall = true;
      } else if (type === 'RUN' || type === 'FOUR' || type === 'SIX' || type === 'DOT') {
        runs = val;
        isLegalBall = true;
      } else if (isWicket) {
        runs = val;
        isLegalBall = extraType !== 'WIDE' && extraType !== 'NO_BALL';
      } else if (isDeductRun) {
        runs = val < 0 ? val : -(val || 1);
        isLegalBall = false;
      } else if (isDeductWicket) {
        runs = 0;
        isLegalBall = false;
      }

      if (isAway) {
        awayRuns = Math.max(0, awayRuns + runs);
        if (isWicket) awayWickets += 1;
        if (isDeductWicket) awayWickets = Math.max(0, awayWickets - 1);
        if (isLegalBall) awayLegalBalls += 1;
      } else {
        homeRuns = Math.max(0, homeRuns + runs);
        if (isWicket) homeWickets += 1;
        if (isDeductWicket) homeWickets = Math.max(0, homeWickets - 1);
        if (isLegalBall) homeLegalBalls += 1;
      }
    }

    const homeOversText = this.formatOvers(homeLegalBalls);
    const awayOversText = this.formatOvers(awayLegalBalls);

    const isHomeOverComplete = homeLegalBalls >= maxLegalBalls;
    const isAwayOverComplete = awayLegalBalls >= maxLegalBalls;

    let statusText = 'Match In Progress';
    if (awayLegalBalls > 0 || currentInnings === 2) {
      const target = homeRuns + 1;
      const runsNeeded = target - awayRuns;
      if (awayRuns >= target) {
        const wRem = 10 - awayWickets;
        statusText = `${awayTeamName} won by ${wRem} wicket${wRem === 1 ? '' : 's'}`;
      } else if (awayWickets >= 10 || isAwayOverComplete) {
        const margin = homeRuns - awayRuns;
        if (margin > 0) {
          statusText = `${homeTeamName} won by ${margin} run${margin === 1 ? '' : 's'}${isAwayOverComplete ? ' (Complete Over)' : ''}`;
        } else if (margin === 0) {
          statusText = `Match Tied!${isAwayOverComplete ? ' (Complete Over)' : ''}`;
        }
      } else if (runsNeeded > 0) {
        statusText = `${awayTeamName} need ${runsNeeded} run${runsNeeded === 1 ? '' : 's'} to win`;
      }
    } else if (isHomeOverComplete) {
      statusText = `Complete Over • 1st Innings Completed (${maxOvers} Ov) • Target: ${homeRuns + 1}`;
    } else if (homeLegalBalls > 0) {
      statusText = `1st Innings in progress`;
    }

    const isOverComplete = (currentInnings === 1 && isHomeOverComplete) || (currentInnings === 2 && isAwayOverComplete);
    const isInningsComplete = (currentInnings === 1 && (isHomeOverComplete || homeWickets >= 10));
    const isMatchComplete = (currentInnings === 2 && (awayRuns >= homeRuns + 1 || isAwayOverComplete || awayWickets >= 10));

    return {
      homeScore: homeRuns,
      awayScore: awayRuns,
      homeWickets,
      awayWickets,
      homeOversText,
      awayOversText,
      periodText: currentInnings === 1 ? '1st Innings' : '2nd Innings',
      statusText,
      maxOvers,
      isOverComplete,
      isInningsComplete,
      isMatchComplete,
      stateData: {
        homeLegalBalls,
        awayLegalBalls,
        maxLegalBalls,
        maxOvers,
      },
    };
  }
}
