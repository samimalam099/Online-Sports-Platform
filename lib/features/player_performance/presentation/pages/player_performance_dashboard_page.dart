import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/player_performance_providers.dart';

import '../../../../core/localization/app_localizations.dart';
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
        title: Text(context.tr('Player Performance Intelligence')),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: context.tr('View Report'),
            onPressed: () => context.push('/player/report'),
          ),
          IconButton(
            icon: const Icon(Icons.fitness_center_rounded),
            tooltip: context.tr('Training History'),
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
                              context.tr('{toUpperCase} PLAYER', {'toUpperCase': '${profile.primarySport.toUpperCase()}'}),
                              style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              context.tr('{toUpperCase} • {experienceYears} Years Exp', {'toUpperCase': '${profile.skillLevel.toUpperCase()}', 'experienceYears': '${profile.experienceYears}'}),
                              style: AppTypography.subtitle2,
                            ),
                            AppSpacing.gapXs,
                            Text(
                              context.tr('Position: {preferredPosition}', {'preferredPosition': '${profile.preferredPosition}'}),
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
              error: (err, _) => Text(context.tr('Error: {err}', {'err': '$err'})),
            ),

            AppSpacing.gapLg,

            // Quick Navigation Chips
            Row(
              children: [
                Expanded(
                  child: ActionChip(
                    avatar: const Icon(Icons.flag_rounded, size: 16),
                    label: Text(context.tr('Goals Tracker')),
                    onPressed: () => context.push('/player/goals'),
                  ),
                ),
                AppSpacing.gapSm,
                Expanded(
                  child: ActionChip(
                    avatar: const Icon(Icons.emoji_events_rounded, size: 16),
                    label: Text(context.tr('Personal Records')),
                    onPressed: () => context.push('/player/records'),
                  ),
                ),
              ],
            ),

            AppSpacing.gapLg,

            // Skill Performance Metrics Section
            Text(context.tr('Skill Performance Metrics'), style: AppTypography.heading3),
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
                          context.tr('Source: {name} • Status: {name2}', {'name': '${m.source.name}', 'name2': '${m.reviewStatus.name}'})),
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
              error: (err, _) => Text(context.tr('Error loading metrics: {err}', {'err': '$err'})),
            ),

            AppSpacing.gapLg,

            // Active Goals Section
            Text(context.tr('Active Performance Goals'), style: AppTypography.heading3),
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
                              context.tr('Current: {currentValue} {unit} / Target: {targetValue} {unit2}', {'currentValue': '${g.currentValue}', 'unit': '${g.unit}', 'targetValue': '${g.targetValue}', 'unit2': '${g.unit}'}),
                              style: AppTypography.caption),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading goals: {err}', {'err': '$err'})),
            ),

            AppSpacing.gapLg,

            // Recent Video Analyses Section
            Text(context.tr('Recent AI Video Analyses'), style: AppTypography.heading3),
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
                          context.tr('Status: {name} • {durationSeconds}s', {'name': '${v.status.name}', 'durationSeconds': '${v.durationSeconds}'})),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(
                          '/player/video-analysis-detail?videoId=${v.id}'),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading videos: {err}', {'err': '$err'})),
            ),

            AppSpacing.gapLg,

            // Personal Records Summary
            Text(context.tr('Personal Milestone Records'), style: AppTypography.heading3),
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
                      subtitle: Text(context.tr('Source: {source}', {'source': '${r.source}'})),
                      trailing: Text('${r.value} ${r.unit}',
                          style: AppTypography.subtitle1
                              .copyWith(fontWeight: FontWeight.bold)),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text(context.tr('Error loading records: {err}', {'err': '$err'})),
            ),
          ],
        ),
      ),
    );
  }
}
