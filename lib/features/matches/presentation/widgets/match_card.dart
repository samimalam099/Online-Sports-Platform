import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/sports_match.dart';

class MatchCard extends StatelessWidget {
  final SportsMatch match;

  const MatchCard({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final isLive = match.isLive;
    final isCompleted = match.isCompleted;

    return AppCard(
      onTap: () => context.push('/match/${match.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Tournament name & Match type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  match.tournamentName ?? 'Local Friendly',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.lightTextMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isLive
                      ? Colors.red.withAlpha(30)
                      : (isCompleted
                          ? Colors.grey.withAlpha(30)
                          : AppColors.primary.withAlpha(30)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  match.status.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isLive
                        ? Colors.red
                        : (isCompleted ? Colors.grey : AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapSm,

          // Teams & Scoreboard Summary
          Row(
            children: [
              // Team A
              Expanded(
                child: Column(
                  children: [
                    Text(
                      match.teamALogo,
                      style: const TextStyle(fontSize: 28),
                    ),
                    AppSpacing.gapXs,
                    Text(
                      match.teamAName,
                      style: AppTypography.h3,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (match.score != null) ...[
                      AppSpacing.gapXs,
                      Text(
                        match.score!.homeSummary,
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // VS badge / Score Divider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    Text(
                      'VS',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightTextMuted,
                      ),
                    ),
                    if (match.score != null) ...[
                      AppSpacing.gapXs,
                      Text(
                        match.score!.matchStatusSummary,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ],
                ),
              ),

              // Team B
              Expanded(
                child: Column(
                  children: [
                    Text(
                      match.teamBLogo,
                      style: const TextStyle(fontSize: 28),
                    ),
                    AppSpacing.gapXs,
                    Text(
                      match.teamBName,
                      style: AppTypography.h3,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (match.score != null) ...[
                      AppSpacing.gapXs,
                      Text(
                        match.score!.awaySummary,
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,
          const Divider(height: 1),
          AppSpacing.gapSm,

          // Footer: Time, Date, Venue
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 14, color: AppColors.lightTextMuted),
              AppSpacing.gapXs,
              Text(
                '${match.scheduledDate} • ${match.startTime}',
                style: AppTypography.caption,
              ),
              const Spacer(),
              const Icon(Icons.location_on_outlined,
                  size: 14, color: AppColors.lightTextMuted),
              AppSpacing.gapXs,
              Expanded(
                child: Text(
                  match.venueName,
                  style: AppTypography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
