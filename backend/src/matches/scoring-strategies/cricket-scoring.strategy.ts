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

      const isAwayInnings = period === 'INNINGS_2' || meta.teamType === 'AWAY';
      if (isAwayInnings) currentInnings = 2;

      let runs = 0;
      let isExtra = type === 'EXTRA' || extraType !== '';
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

      if (isAwayInnings) {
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

    let statusText = 'Match In Progress';
    if (awayLegalBalls > 0 || currentInnings === 2) {
      const target = homeRuns + 1;
      const runsNeeded = target - awayRuns;
      if (awayRuns >= target) {
        const wRem = 10 - awayWickets;
        statusText = `${awayTeamName} won by ${wRem} wicket${wRem === 1 ? '' : 's'}`;
      } else if (awayWickets >= 10 || awayLegalBalls >= 120) {
        const margin = homeRuns - awayRuns;
        if (margin > 0) {
          statusText = `${homeTeamName} won by ${margin} run${margin === 1 ? '' : 's'}`;
        } else if (margin === 0) {
          statusText = `Match Tied!`;
        }
      } else if (runsNeeded > 0) {
        statusText = `${awayTeamName} need ${runsNeeded} run${runsNeeded === 1 ? '' : 's'} to win`;
      }
    } else if (homeLegalBalls > 0) {
      statusText = `1st Innings in progress`;
    }

    return {
      homeScore: homeRuns,
      awayScore: awayRuns,
      homeWickets,
      awayWickets,
      homeOversText,
      awayOversText,
      periodText: currentInnings === 1 ? '1st Innings' : '2nd Innings',
      statusText,
      stateData: {
        homeLegalBalls,
        awayLegalBalls,
      },
    };
  }
}
