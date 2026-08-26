import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/player_performance_providers.dart';

class PlayerPerformanceDashboardPage extends ConsumerWidget {
  const PlayerPerformanceDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(playerPerformanceProfileProvider);
    final metricsAsync = ref.watch(performanceMetricsProvider);
    final goalsAsync = ref.watch(playerGoalsProvider);
    final videosAsync = ref.watch(playerVideosProvider);
    final recordsAsync = ref.watch(playerPersonalRecordsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Performance Intelligence'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'View Report',
            onPressed: () => context.push('/player/report'),
          ),
          IconButton(
            icon: const Icon(Icons.fitness_center_rounded),
            tooltip: 'Training History',
            onPressed: () => context.push('/player/training'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card
            profileAsync.when(
              data: (profile) => Card(
                elevation: 2,
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primary.withAlpha(30),
                        child: Text(
                          profile.primarySport[0].toUpperCase(),
                          style: AppTypography.heading2.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      AppSpacing.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${profile.primarySport.toUpperCase()} PLAYER',
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              '${profile.skillLevel.toUpperCase()} • ${profile.experienceYears} Years Exp',
                              style: AppTypography.subtitle2,
                            ),
                            AppSpacing.gapXs,
                            Text(
                              'Position: ${profile.preferredPosition}',
                              style: AppTypography.body2,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (err, _) => Text('Error: $err'),
            ),

            AppSpacing.gapLg,

            // Quick Navigation Chips
            Row(
              children: [
                Expanded(
                  child: ActionChip(
                    avatar: const Icon(Icons.flag_rounded, size: 16),
                    label: const Text('Goals Tracker'),
                    onPressed: () => context.push('/player/goals'),
                  ),
                ),
                AppSpacing.gapSm,
                Expanded(
                  child: ActionChip(
                    avatar: const Icon(Icons.emoji_events_rounded, size: 16),
                    label: const Text('Personal Records'),
                    onPressed: () => context.push('/player/records'),
                  ),
                ),
              ],
            ),

            AppSpacing.gapLg,

            // Skill Performance Metrics Section
            Text('Skill Performance Metrics', style: AppTypography.heading3),
            AppSpacing.gapSm,

            metricsAsync.when(
              data: (metrics) => Column(
                children: metrics.map((m) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.speed_rounded,
                          color: AppColors.primary),
                      title: Text(m.skillName),
                      subtitle: Text(
                          'Source: ${m.source.name} • Status: ${m.reviewStatus.name}'),
                      trailing: Text(
                        '${m.value} ${m.unit}',
                        style: AppTypography.subtitle1.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading metrics: $err'),
            ),

            AppSpacing.gapLg,

            // Active Goals Section
            Text('Active Performance Goals', style: AppTypography.heading3),
            AppSpacing.gapSm,

            goalsAsync.when(
              data: (goals) => Column(
                children: goals.map((g) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: AppSpacing.insetAllMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(g.title, style: AppTypography.subtitle1),
                              Text(
                                  '${g.progressPercentage.toStringAsFixed(0)}%',
                                  style: AppTypography.body2
                                      .copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          AppSpacing.gapXs,
                          LinearProgressIndicator(
                            value: g.progressPercentage / 100,
                            backgroundColor: Colors.grey.withAlpha(40),
                          ),
                          AppSpacing.gapXs,
                          Text(
                              'Current: ${g.currentValue} ${g.unit} / Target: ${g.targetValue} ${g.unit}',
                              style: AppTypography.caption),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading goals: $err'),
            ),

            AppSpacing.gapLg,

            // Recent Video Analyses Section
            Text('Recent AI Video Analyses', style: AppTypography.heading3),
            AppSpacing.gapSm,

            videosAsync.when(
              data: (videos) => Column(
                children: videos.map((v) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.video_library_rounded,
                          color: AppColors.primary),
                      title: Text(v.title),
                      subtitle: Text(
                          'Status: ${v.status.name} • ${v.durationSeconds}s'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(
                          '/player/video-analysis-detail?videoId=${v.id}'),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading videos: $err'),
            ),

            AppSpacing.gapLg,

            // Personal Records Summary
            Text('Personal Milestone Records', style: AppTypography.heading3),
            AppSpacing.gapSm,

            recordsAsync.when(
              data: (records) => Column(
                children: records.map((r) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.workspace_premium_rounded,
                          color: Colors.amber),
                      title: Text(r.metric),
                      subtitle: Text('Source: ${r.source}'),
                      trailing: Text('${r.value} ${r.unit}',
                          style: AppTypography.subtitle1
                              .copyWith(fontWeight: FontWeight.bold)),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Error loading records: $err'),
            ),
          ],
        ),
      ),
    );
  }
}
