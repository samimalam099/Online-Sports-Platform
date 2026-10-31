import { Injectable } from '@nestjs/common';

export interface CalculatedPlayerStats {
  runs: number;
  ballsFaced: number;
  fours: number;
  sixes: number;
  strikeRate: number;
  isOut: boolean;
  dismissalText?: string | null;
  wickets: number;
  oversBowled?: string | null;
  runsConceded: number;
  maidens: number;
  economyRate: number;
  catches: number;
  runOuts: number;
  stumpings: number;
  goals: number;
  assists: number;
  minutesPlayed: number;
  cleanSheet: boolean;
  yellowCards: number;
  redCards: number;
  points: number;
  setsWon: number;
  setsLost: number;
  gamesWon: number;
  gamesLost: number;
  touchPoints: number;
  tacklePoints: number;
  customStats?: Record<string, any>;
}

@Injectable()
export class SportPerformanceService {
  /**
   * Dynamically calculates sport-specific statistics for a single player in a match
   */
  calculatePlayerMatchStats(
    sportName: string,
    playerStatsFromScorecard: any,
    isWinner: boolean,
    teamConcededScore = 0,
  ): CalculatedPlayerStats {
    const sName = (sportName || '').trim().toUpperCase();
    const p = playerStatsFromScorecard || {};

    const runs = Number(p.runs || 0);
    const ballsFaced = Number(p.balls || p.ballsFaced || 0);
    const fours = Number(p.fours || 0);
    const sixes = Number(p.sixes || 0);
    const strikeRate =
      ballsFaced > 0 ? parseFloat(((runs / ballsFaced) * 100).toFixed(2)) : 0;
    const isOut = Boolean(p.isOut);
    const dismissalText = p.dismissalText || (isOut ? 'Out' : 'Not Out');

    const wickets = Number(p.wicketsTaken || p.wickets || 0);
    const runsConceded = Number(p.runsConceded || 0);
    const oversBowled = p.overs ? String(p.overs) : null;
    let oversFloat = 0;
    if (oversBowled && oversBowled.includes('.')) {
      const [fullOvers, balls] = oversBowled.split('.').map(Number);
      oversFloat = (fullOvers || 0) + (balls || 0) / 6;
    } else if (oversBowled) {
      oversFloat = parseFloat(oversBowled) || 0;
    }
    const economyRate =
      oversFloat > 0
        ? parseFloat((runsConceded / oversFloat).toFixed(2))
        : Number(p.economy || 0);
    const maidens = Number(p.maidens || 0);

    const catches = Number(p.catches || 0);
    const runOuts = Number(p.runOuts || 0);
    const stumpings = Number(p.stumpings || 0);

    const goals = Number(p.goals || 0);
    const assists = Number(p.assists || 0);
    const yellowCards = Number(p.yellowCards || 0);
    const redCards = Number(p.redCards || 0);
    const cleanSheet = teamConcededScore === 0 && (goals > 0 || isWinner);

    const points = Number(p.points || p.score || 0);
    const setsWon = Number(p.setsWon || 0);
    const setsLost = Number(p.setsLost || 0);
    const gamesWon = Number(p.gamesWon || 0);
    const gamesLost = Number(p.gamesLost || 0);

    const touchPoints = Number(p.touchPoints || 0);
    const tacklePoints = Number(p.tacklePoints || 0);

    const customStats: Record<string, any> = {};

    if (sName.includes('CRICKET')) {
      customStats.fours = fours;
      customStats.sixes = sixes;
      customStats.strikeRate = strikeRate;
      customStats.economyRate = economyRate;
      customStats.maidens = maidens;
      customStats.catches = catches;
      customStats.runOuts = runOuts;
      customStats.stumpings = stumpings;
    } else if (sName.includes('FOOTBALL') || sName.includes('SOCCER')) {
      customStats.goals = goals;
      customStats.assists = assists;
      customStats.cleanSheet = cleanSheet;
      customStats.yellowCards = yellowCards;
      customStats.redCards = redCards;
    } else if (sName.includes('TENNIS') || sName.includes('BADMINTON') || sName.includes('SQUASH')) {
      customStats.setsWon = setsWon;
      customStats.setsLost = setsLost;
      customStats.gamesWon = gamesWon;
      customStats.gamesLost = gamesLost;
      customStats.points = points;
    } else if (sName.includes('KABADDI')) {
      customStats.touchPoints = touchPoints;
      customStats.tacklePoints = tacklePoints;
      customStats.bonusPoints = Number(p.bonusPoints || 0);
      customStats.points = touchPoints + tacklePoints + Number(p.bonusPoints || 0);
    } else if (sName.includes('BASKETBALL')) {
      customStats.threePointers = Number(p.threePointers || 0);
      customStats.freeThrows = Number(p.freeThrows || 0);
      customStats.fouls = Number(p.fouls || 0);
      customStats.points = points;
    }

    return {
      runs,
      ballsFaced,
      fours,
      sixes,
      strikeRate,
      isOut,
      dismissalText,
      wickets,
      oversBowled,
      runsConceded,
      maidens,
      economyRate,
      catches,
      runOuts,
      stumpings,
      goals,
      assists,
      minutesPlayed: 90,
      cleanSheet,
      yellowCards,
      redCards,
      points,
      setsWon,
      setsLost,
      gamesWon,
      gamesLost,
      touchPoints,
      tacklePoints,
      customStats,
    };
  }

  /**
   * Re-calculates career averages from all completed player match statistics
   */
  calculateCareerAverages(allMatchStats: any[]) {
    let totalRuns = 0;
    let totalBallsFaced = 0;
    let totalDismissals = 0;
    let totalFours = 0;
    let totalSixes = 0;
    let highestScore = 0;

    let totalWickets = 0;
    let totalRunsConceded = 0;
    let totalOversFloat = 0;
    let totalMaidens = 0;
    let bestBowlingWickets = 0;
    let bestBowlingRuns = 999;

    let totalGoals = 0;
    let totalAssists = 0;
    let totalCleanSheets = 0;

    let totalSetsWon = 0;
    let totalSetsLost = 0;
    let totalPoints = 0;

    for (const s of allMatchStats) {
      // Batting
      const r = Number(s.runs || 0);
      totalRuns += r;
      totalBallsFaced += Number(s.ballsFaced || 0);
      totalFours += Number(s.fours || 0);
      totalSixes += Number(s.sixes || 0);
      if (r > highestScore) highestScore = r;
      if (s.isOut) totalDismissals += 1;

      // Bowling
      const w = Number(s.wickets || 0);
      const rc = Number(s.runsConceded || 0);
      totalWickets += w;
      totalRunsConceded += rc;
      totalMaidens += Number(s.maidens || 0);
      if (s.oversBowled && s.oversBowled.includes('.')) {
        const [o, b] = s.oversBowled.split('.').map(Number);
        totalOversFloat += (o || 0) + (b || 0) / 6;
      } else if (s.oversBowled) {
        totalOversFloat += parseFloat(s.oversBowled) || 0;
      }
      if (w > bestBowlingWickets || (w === bestBowlingWickets && rc < bestBowlingRuns)) {
        bestBowlingWickets = w;
        bestBowlingRuns = rc;
      }

      // Football
      totalGoals += Number(s.goals || 0);
      totalAssists += Number(s.assists || 0);
      if (s.cleanSheet) totalCleanSheets += 1;

      // Racket & Other
      totalSetsWon += Number(s.setsWon || 0);
      totalSetsLost += Number(s.setsLost || 0);
      totalPoints += Number(s.points || 0);
    }

    const battingAverage =
      totalDismissals > 0
        ? parseFloat((totalRuns / totalDismissals).toFixed(2))
        : totalRuns;
    const strikeRate =
      totalBallsFaced > 0
        ? parseFloat(((totalRuns / totalBallsFaced) * 100).toFixed(2))
        : 0;
    const bowlingEconomy =
      totalOversFloat > 0
        ? parseFloat((totalRunsConceded / totalOversFloat).toFixed(2))
        : 0;
    const bowlingAverage =
      totalWickets > 0
        ? parseFloat((totalRunsConceded / totalWickets).toFixed(2))
        : 0;

    return {
      totalRuns,
      totalBallsFaced,
      totalFours,
      totalSixes,
      highestScore,
      battingAverage,
      strikeRate,
      totalWickets,
      totalRunsConceded,
      bowlingEconomy,
      bowlingAverage,
      totalMaidens,
      bestBowling:
        bestBowlingWickets > 0 ? `${bestBowlingWickets}/${bestBowlingRuns}` : 'N/A',
      totalGoals,
      totalAssists,
      totalCleanSheets,
      totalSetsWon,
      totalSetsLost,
      setWinRate:
        totalSetsWon + totalSetsLost > 0
          ? parseFloat(
              ((totalSetsWon / (totalSetsWon + totalSetsLost)) * 100).toFixed(2),
            )
          : 0,
      totalPoints,
    };
  }
}
