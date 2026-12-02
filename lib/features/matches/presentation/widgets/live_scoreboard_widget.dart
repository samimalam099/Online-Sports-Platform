import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/sports_match.dart';

import '../../../../core/localization/app_localizations.dart';
class LiveScoreboardWidget extends StatelessWidget {
  final SportsMatch match;

  const LiveScoreboardWidget({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final score = match.score;

    return Container(
      padding: AppSpacing.insetAllMd,
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(60)),
      ),
      child: Column(
        children: [
          // Live or Completed status badge
          if (match.isLive)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                AppSpacing.gapXs,
                Text(
                  context.tr('LIVE SCORE'),
                  style: AppTypography.caption.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            )
          else if (match.isCompleted)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Colors.green, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        context.tr('MATCH COMPLETED'),
                        style: AppTypography.caption.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          AppSpacing.gapSm,

          // Main Scoreboard Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Team A
              Expanded(
                child: Column(
                  children: [
                    Text(match.teamALogo, style: const TextStyle(fontSize: 36)),
                    AppSpacing.gapXs,
                    Text(
                      match.teamAName,
                      style: AppTypography.h2,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (score != null) ...[
                      AppSpacing.gapXs,
                      Text(
                        score.homeSummary,
                        style: AppTypography.h1.copyWith(
                          color: AppColors.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),

              // VS / Center Text
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  children: [
                    Text(
                      context.tr('VS'),
                      style: AppTypography.caption,
                    ),
                    if (score != null &&
                        score.matchStatusSummary.isNotEmpty) ...[
                      AppSpacing.gapXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          score.matchStatusSummary,
                          style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Team B
              Expanded(
                child: Column(
                  children: [
                    Text(match.teamBLogo, style: const TextStyle(fontSize: 36)),
                    AppSpacing.gapXs,
                    Text(
                      match.teamBName,
                      style: AppTypography.h2,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (score != null) ...[
                      AppSpacing.gapXs,
                      Text(
                        score.awaySummary,
                        style: AppTypography.h1.copyWith(
                          color: AppColors.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
