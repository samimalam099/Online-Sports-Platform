import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../providers/sports_profile_providers.dart';
import '../widgets/achievements_widget.dart';
import '../widgets/interest_visualizer_widget.dart';
import '../widgets/sports_stats_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class PublicPlayerProfilePage extends ConsumerWidget {
  final String playerId;

  const PublicPlayerProfilePage({
    super.key,
    required this.playerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileAsync = ref.watch(sportsProfileProvider(playerId));
    final visibilityAsync =
        ref.watch(profileVisibilitySettingsProvider(playerId));
    final achievementsAsync = ref.watch(achievementsProvider(playerId));
    final statsAsync = ref.watch(sportsStatsProvider(playerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Public Player Profile')),
      ),
      body: profileAsync.when(
        data: (profile) {
          final vis = visibilityAsync.value;
          final primary = profile.primarySports.isNotEmpty
              ? profile.primarySports.first
              : 'Sports Player';
          final skill =
              profile.skillLevels[primary]?.displayName ?? 'Intermediate';

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card (Masking exact home address & private details)
                AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.primary.withAlpha(40),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                      AppSpacing.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Player Profile'),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            AppSpacing.gapXs,
                            Text(
                              '$primary • $skill',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            AppSpacing.gapXs,
                            Text(
                              context.tr('Verified Athlete Profile'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapMd,

                // Primary Sports Badges
                if (vis?.sportsVisibility ?? true) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Sports & Skill Levels'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        AppSpacing.gapSm,
                        Wrap(
                          spacing: 8,
                          children: profile.primarySports.map((s) {
                            final sk = profile.skillLevels[s]?.displayName ??
                                'Beginner';
                            return Chip(
                              avatar: const Icon(Icons.sports_cricket_rounded,
                                  size: 16, color: AppColors.primary),
                              label: Text('$s ($sk)'),
                              backgroundColor: AppColors.primary.withAlpha(20),
                              side: BorderSide.none,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapMd,
                  InterestVisualizerWidget(interests: profile.sportInterests),
                  AppSpacing.gapMd,
                ],

                // Achievements Section (if visible)
                if (vis?.achievementsVisibility ?? true) ...[
                  achievementsAsync.when(
                    data: (achs) => AchievementsWidget(achievements: achs),
                    loading: () => const AppLoading(),
                    error: (e, _) => const SizedBox(),
                  ),
                  AppSpacing.gapMd,
                ],

                // Statistics Section
                statsAsync.when(
                  data: (stats) => SportsStatsWidget(stats: stats),
                  loading: () => const AppLoading(),
                  error: (e, _) => const SizedBox(),
                ),
                AppSpacing.gapLg,
              ],
            ),
          );
        },
        loading: () => AppLoading(message: context.tr('Loading player profile...')),
        error: (err, _) => AppErrorView(message: err.toString()),
      ),
    );
  }
}
