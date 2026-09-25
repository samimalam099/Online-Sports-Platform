import { ISportScoringStrategy, ScoringResult } from './sport-scoring.interface';

export class DefaultSportsScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], currentSnapshot?: any): ScoringResult {
    let homeScore = 0;
    let awayScore = 0;

    for (const evt of events) {
      if (evt.isReversed) continue;
      const type = (evt.eventType || '').toUpperCase();
      const val = evt.eventValue !== undefined ? evt.eventValue : 1;
      const meta = evt.metadata || {};
      const isAway = meta.teamType === 'AWAY' || meta.isAway === true;

      if (type === 'DEDUCT' || type === 'MINUS') {
        if (isAway) awayScore = Math.max(0, awayScore - val);
        else homeScore = Math.max(0, homeScore - val);
      } else if (type === 'OWN_GOAL') {
        if (isAway) homeScore += val;
        else awayScore += val;
      } else if (type !== 'FOUL' && type !== 'CARD' && type !== 'TIMEOUT' && type !== 'WARNING') {
        if (isAway) awayScore += val;
        else homeScore += val;
      }
    }

    return {
      homeScore,
      awayScore,
      homeWickets: 0,
      awayWickets: 0,
      homeOversText: '0.0',
      awayOversText: '0.0',
      periodText: 'Match Active',
      statusText: homeScore === awayScore ? 'Tied' : homeScore > awayScore ? 'Home team leading' : 'Away team leading',
    };
  }
}

