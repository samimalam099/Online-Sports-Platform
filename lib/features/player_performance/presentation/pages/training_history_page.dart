import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/player_performance_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class TrainingHistoryPage extends ConsumerWidget {
  const TrainingHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(trainingHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Training History Log')),
      ),
      body: historyAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(
                child: Text(context.tr('No training sessions recorded yet.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllLg,
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final s = sessions[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${s.sportId.toUpperCase()} • ${s.type.name.toUpperCase()}',
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(context.tr('{durationMinutes} min', {'durationMinutes': '${s.durationMinutes}'}),
                              style: AppTypography.subtitle2),
                        ],
                      ),
                      AppSpacing.gapXs,
                      Text(s.notes, style: AppTypography.body1),
                      AppSpacing.gapSm,
                      Row(
                        children: [
                          if (s.coachId != null)
                            Chip(
                              label: Text(context.tr('Coach: {coachId}', {'coachId': '${s.coachId}'}),
                                  style: AppTypography.caption),
                            ),
                          if (s.academyId != null) ...[
                            AppSpacing.gapXs,
                            Chip(
                              label: Text(context.tr('Academy: {academyId}', {'academyId': '${s.academyId}'}),
                                  style: AppTypography.caption),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading history: {err}', {'err': '$err'}))),
      ),
    );
  }
}
