import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/sport_interest.dart';

import '../../../../core/localization/app_localizations.dart';
class InterestVisualizerWidget extends StatelessWidget {
  final List<SportInterest> interests;

  const InterestVisualizerWidget({
    super.key,
    required this.interests,
  });

  Color _getBarColor(double score) {
    if (score >= 80.0) return AppColors.primary;
    if (score >= 50.0) return AppColors.secondary;
    return AppColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = List<SportInterest>.from(interests)
      ..sort((a, b) => b.interestScore.compareTo(a.interestScore));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Your Sports Interests'),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(Icons.auto_graph_rounded, color: AppColors.primary),
            ],
          ),
          AppSpacing.gapSm,
          Text(
            context.tr('Personalization signals based on your activity & explicit choices.'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.darkTextMuted,
            ),
          ),
          AppSpacing.gapMd,
          if (sorted.isEmpty)
            Text(context.tr('No sports interests recorded yet.'))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => AppSpacing.gapSm,
              itemBuilder: (ctx, i) {
                final item = sorted[i];
                final percent = item.interestScore.toInt();
                final barColor = _getBarColor(item.interestScore);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              item.sportName,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            AppSpacing.gapXs,
                            Chip(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              label: Text(
                                item.skillLevel.displayName,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$percent%',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: barColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapXs,
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (item.interestScore / 100.0).clamp(0.05, 1.0),
                        minHeight: 8,
                        backgroundColor: barColor.withAlpha(30),
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
