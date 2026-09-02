import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

export interface EvaluationResult {
  eligible: boolean;
  progress: number;
  target: number;
  reason?: string;
}

@Injectable()
export class AchievementEngineService {
  constructor(private readonly prisma: PrismaService) {}

  async evaluateEligibility(
    playerId: string,
    achievementId: string,
  ): Promise<EvaluationResult> {
    const achievement = await this.prisma.achievement.findUnique({
      where: { id: achievementId },
    });

    if (!achievement || !achievement.isActive) {
      return { eligible: false, progress: 0, target: 0, reason: 'Achievement not found or inactive' };
    }

    const target = achievement.criteriaValue || 1;

    // Fetch player statistics (either for specific sport or aggregate across sports)
    const statsList = await this.prisma.playerStatistic.findMany({
      where: {
        playerId,
        ...(achievement.sportId ? { sportId: achievement.sportId } : {}),
      },
    });

    let currentStat = 0;
    const type = achievement.criteriaType ? achievement.criteriaType.toUpperCase() : 'MATCHES_PLAYED';

    for (const stat of statsList) {
      switch (type) {
        case 'MATCH_WIN':
        case 'WINS':
          currentStat += stat.wins;
          break;
        case 'MATCHES_PLAYED':
        case 'PARTICIPATION':
          currentStat += stat.matchesPlayed;
          break;
        case 'RUNS':
          currentStat += stat.runs;
          break;
        case 'WICKETS':
          currentStat += stat.wickets;
          break;
        case 'GOALS':
          currentStat += stat.goals;
          break;
        case 'ASSISTS':
          currentStat += stat.assists;
          break;
        case 'POINTS':
          currentStat += stat.points;
          break;
        case 'CLEAN_SHEET':
          currentStat += stat.cleanSheets;
          break;
        case 'HAT_TRICK':
          currentStat += stat.hatTricks;
          break;
        case 'STREAK':
          currentStat = Math.max(currentStat, stat.streak);
          break;
        case 'TOURNAMENT_WIN':
        case 'TOURNAMENT_PARTICIPATION':
        case 'MILESTONE':
          // Check customStats JSON if available or fallback to matches/wins
          if (stat.customStats && typeof stat.customStats === 'object') {
            const custom = stat.customStats as Record<string, number>;
            currentStat += custom[type] || custom[type.toLowerCase()] || stat.matchesPlayed;
          } else {
            currentStat += stat.matchesPlayed;
          }
          break;
        default:
          currentStat += stat.matchesPlayed;
          break;
      }
    }

    const eligible = currentStat >= target;

    return {
      eligible,
      progress: currentStat,
      target,
      reason: eligible ? undefined : `Player requirement not met (${currentStat}/${target})`,
    };
  }
}
