import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/player_goal.dart';
import '../providers/player_performance_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PlayerGoalsPage extends ConsumerWidget {
  const PlayerGoalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(playerGoalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Performance Goals')),
      ),
      body: goalsAsync.when(
        data: (goals) {
          if (goals.isEmpty) {
            return Center(child: Text(context.tr('No goals created yet.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllLg,
            itemCount: goals.length,
            itemBuilder: (context, index) {
              final g = goals[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(g.title, style: AppTypography.subtitle1),
                          Chip(
                            label: Text(g.status.name.toUpperCase(),
                                style: AppTypography.caption),
                            backgroundColor: g.status == GoalStatus.active
                                ? AppColors.primary.withAlpha(20)
                                : Colors.green.withAlpha(20),
                          ),
                        ],
                      ),
                      AppSpacing.gapXs,
                      Text(g.description, style: AppTypography.body2),
                      AppSpacing.gapSm,
                      LinearProgressIndicator(
                        value: g.progressPercentage / 100,
                        backgroundColor: Colors.grey.withAlpha(40),
                      ),
                      AppSpacing.gapXs,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              context.tr('Progress: {currentValue} / {targetValue} {unit}', {'currentValue': '${g.currentValue}', 'targetValue': '${g.targetValue}', 'unit': '${g.unit}'}),
                              style: AppTypography.caption),
                          Text('${g.progressPercentage.toStringAsFixed(1)}%',
                              style: AppTypography.caption
                                  .copyWith(fontWeight: FontWeight.bold)),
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
        error: (err, _) => Center(child: Text(context.tr('Error loading goals: {err}', {'err': '$err'}))),
      ),
    );
  }
}
