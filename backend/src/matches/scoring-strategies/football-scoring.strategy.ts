import { ISportScoringStrategy, ScoringResult } from './sport-scoring.interface';

export class FootballScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], currentSnapshot?: any): ScoringResult {
    let homeScore = 0;
    let awayScore = 0;

    for (const evt of events) {
      if (evt.isReversed) continue;
      const type = (evt.eventType || '').toUpperCase();
      const meta = evt.metadata || {};
      const isAway = meta.teamType === 'AWAY';

      if (type === 'GOAL' || type === 'PENALTY') {
        if (isAway) awayScore += 1;
        else homeScore += 1;
      } else if (type === 'OWN_GOAL') {
        if (isAway) homeScore += 1;
        else awayScore += 1;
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
      statusText: homeScore === awayScore ? 'Match Tied' : homeScore > awayScore ? 'Home team leading' : 'Away team leading',
    };
  }
}
