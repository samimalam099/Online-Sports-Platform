export interface ScoringResult {
  homeScore: number;
  awayScore: number;
  homeWickets: number;
  awayWickets: number;
  homeOversText: string;
  awayOversText: string;
  periodText: string;
  statusText: string;
  stateData?: Record<string, any>;
}

export interface ISportScoringStrategy {
  calculateScore(events: any[], currentSnapshot?: any): ScoringResult;
}
