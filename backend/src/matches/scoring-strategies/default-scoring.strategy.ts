import { ISportScoringStrategy, ScoringResult } from './sport-scoring.interface';

export class DefaultSportsScoringStrategy implements ISportScoringStrategy {
  calculateScore(events: any[], currentSnapshot?: any): ScoringResult {
    let homeScore = 0;
    let awayScore = 0;

    for (const evt of events) {
      if (evt.isReversed) continue;
      const val = evt.eventValue || 1;
      const meta = evt.metadata || {};
      const isAway = meta.teamType === 'AWAY';

      if (isAway) awayScore += val;
      else homeScore += val;
    }

    return {
      homeScore,
      awayScore,
      homeWickets: 0,
      awayWickets: 0,
      homeOversText: '0.0',
      awayOversText: '0.0',
      periodText: 'Match Active',
      statusText: homeScore === awayScore ? 'Tie' : homeScore > awayScore ? 'Home leading' : 'Away leading',
    };
  }
}
