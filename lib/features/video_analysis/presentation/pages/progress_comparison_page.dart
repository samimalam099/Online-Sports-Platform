import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/progress_comparison.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ProgressComparisonPage extends ConsumerStatefulWidget {
  const ProgressComparisonPage({super.key});

  @override
  ConsumerState<ProgressComparisonPage> createState() =>
      _ProgressComparisonPageState();
}

class _ProgressComparisonPageState
    extends ConsumerState<ProgressComparisonPage> {
  String _selectedSportId = 'tennis';
  String _selectedAnalysisType = 'serve';

  @override
  Widget build(BuildContext context) {
    final comparisonAsync = ref.watch(
      progressComparisonProvider(
          (sportId: _selectedSportId, analysisType: _selectedAnalysisType)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Player Progress Comparison')),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Technical Progress Trends'), style: AppTypography.h2),
            AppSpacing.gapXs,
            Text(
              context.tr('Compare technical metrics across multiple video sessions over time.'),
              style: AppTypography.caption,
            ),
            AppSpacing.gapMd,

            // Selectors Row
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: context.tr('Sport'),
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedSportId,
                    items: [
                      DropdownMenuItem(value: 'tennis', child: Text(context.tr('Tennis'))),
                      DropdownMenuItem(
                          value: 'cricket', child: Text(context.tr('Cricket'))),
                      DropdownMenuItem(
                          value: 'football', child: Text(context.tr('Football'))),
                    ],
                    onChanged: (val) => setState(() => _selectedSportId = val!),
                  ),
                ),
                AppSpacing.gapMd,
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: context.tr('Analysis Type'),
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedAnalysisType,
                    items: [
                      DropdownMenuItem(value: 'serve', child: Text(context.tr('Serve'))),
                      DropdownMenuItem(
                          value: 'forehand', child: Text(context.tr('Forehand'))),
                      DropdownMenuItem(
                          value: 'batting_technique',
                          child: Text(context.tr('Batting Tech'))),
                    ],
                    onChanged: (val) =>
                        setState(() => _selectedAnalysisType = val!),
                  ),
                ),
              ],
            ),
            AppSpacing.gapLg,

            comparisonAsync.when(
              data: (comparison) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overall Trend Banner
                    Container(
                      width: double.infinity,
                      padding: AppSpacing.insetAllMd,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.trending_up_rounded,
                              color: Colors.green, size: 32),
                          AppSpacing.gapMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Overall Trend: {toUpperCase}', {'toUpperCase': '${comparison.overallTrend.name.toUpperCase()}'}),
                                  style: AppTypography.h3
                                      .copyWith(color: Colors.green.shade900),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  comparison.summary,
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.green.shade900),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,

                    Text(context.tr('Metric Trends Across Sessions'),
                        style: AppTypography.h2),
                    AppSpacing.gapMd,

                    ...comparison.metricTrends.map((t) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: AppSpacing.insetAllMd,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(t.metricName, style: AppTypography.h3),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: t.direction ==
                                              MetricTrendDirection.improving
                                          ? Colors.green.withAlpha(30)
                                          : AppColors.primary.withAlpha(30),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      t.direction.name.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: t.direction ==
                                                MetricTrendDirection.improving
                                            ? Colors.green.shade800
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              AppSpacing.gapSm,
                              Text(t.changeDescription,
                                  style: AppTypography.bodyMedium),
                              AppSpacing.gapSm,

                              // Visual Trend Bar
                              Row(
                                children: [
                                  Text(context.tr('Attempt Progression: '),
                                      style: AppTypography.caption),
                                  Expanded(
                                    child: Text(
                                      t.historicalValues
                                          .map((v) => v.toString())
                                          .join(' ➔ '),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
            ),
          ],
        ),
      ),
    );
  }
}
