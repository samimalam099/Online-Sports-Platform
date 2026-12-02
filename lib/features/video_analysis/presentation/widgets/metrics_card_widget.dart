import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/performance_metric.dart';

import '../../../../core/localization/app_localizations.dart';
class MetricsCardWidget extends StatelessWidget {
  final PerformanceMetric metric;

  const MetricsCardWidget({super.key, required this.metric});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  metric.name,
                  style: AppTypography.h3,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${metric.value} ${metric.unit}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.gapXs,
            Text(
              context.tr('Category: {category}', {'category': '${metric.category}'}),
              style: AppTypography.caption,
            ),
            AppSpacing.gapSm,
            Text(
              metric.interpretation,
              style: AppTypography.bodyMedium,
            ),
            AppSpacing.gapXs,
            Row(
              children: [
                Icon(
                  Icons.verified_rounded,
                  size: 14,
                  color: Colors.green.shade700,
                ),
                const SizedBox(width: 4),
                Text(
                  context.tr('CV Confidence: {toStringAsFixed}% ({name})', {'toStringAsFixed': '${(metric.confidence * 100).toStringAsFixed(0)}', 'name': '${metric.confidenceLevel.name}'}),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
