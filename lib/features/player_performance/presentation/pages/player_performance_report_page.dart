import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/player_performance_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayerPerformanceReportPage extends ConsumerWidget {
  const PlayerPerformanceReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(playerPerformanceReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Performance Report')),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content:
                        Text(context.tr('Report ready to share with authorized coach.'))),
              );
            },
          ),
        ],
      ),
      body: reportAsync.when(
        data: (report) {
          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(report.title, style: AppTypography.heading3),
                        AppSpacing.gapXs,
                        Text(
                            'Generated: ${report.generatedAt.toString().split(' ')[0]}',
                            style: AppTypography.caption),
                        AppSpacing.gapMd,
                        Text(context.tr('Executive Overview'),
                            style: AppTypography.subtitle1),
                        AppSpacing.gapXs,
                        Text(report.overview, style: AppTypography.body1),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,
                Text(context.tr('Metrics Snapshot'), style: AppTypography.heading3),
                AppSpacing.gapSm,
                ...report.metrics.map((m) {
                  return Card(
                    child: ListTile(
                      title: Text(m.skillName),
                      subtitle: Text(context.tr('Review Status: {name}', {'name': '${m.reviewStatus.name}'})),
                      trailing: Text('${m.value} ${m.unit}',
                          style: AppTypography.subtitle2),
                    ),
                  );
                }),
                AppSpacing.gapLg,
                Text(context.tr('Coach Recommendations'), style: AppTypography.heading3),
                AppSpacing.gapSm,
                ...report.coachNotes.map((note) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.psychology_rounded,
                          color: AppColors.primary),
                      title: Text(note, style: AppTypography.body1),
                    ),
                  );
                }),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading report: {err}', {'err': '$err'}))),
      ),
    );
  }
}
