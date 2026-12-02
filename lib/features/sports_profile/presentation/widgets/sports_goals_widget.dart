import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/sports_goal.dart';

import '../../../../core/localization/app_localizations.dart';
class SportsGoalsWidget extends StatelessWidget {
  final List<SportsGoal> goals;

  const SportsGoalsWidget({
    super.key,
    required this.goals,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag_rounded, color: AppColors.primary),
              AppSpacing.gapSm,
              Text(
                context.tr('Sports Goals'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          AppSpacing.gapMd,
          if (goals.isEmpty)
            Text(context.tr('No goals selected.'))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: goals.map((goal) {
                return Chip(
                  avatar: const Icon(Icons.check_circle_outline_rounded,
                      size: 16, color: AppColors.primary),
                  label: Text(
                    goal.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  backgroundColor: AppColors.primary.withAlpha(20),
                  side: BorderSide.none,
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
