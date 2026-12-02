import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/video_analysis_providers.dart';
import '../widgets/coach_review_modal_widget.dart';
import '../widgets/delete_confirmation_dialog.dart';
import '../widgets/metrics_card_widget.dart';
import '../widgets/quality_warning_widget.dart';
import '../widgets/recommendation_card_widget.dart';
import '../widgets/share_modal_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoAnalysisReportPage extends ConsumerWidget {
  final String sessionId;

  const VideoAnalysisReportPage({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(videoAnalysisReportProvider(sessionId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('AI Performance Report')),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: context.tr('Share & Privacy'),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => ShareModalWidget(sessionId: sessionId),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppColors.error),
            tooltip: context.tr('Delete Analysis'),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => DeleteConfirmationDialog(
                  onConfirm: () async {
                    await ref
                        .read(videoAnalysisRepositoryProvider)
                        .deleteAnalysis(sessionId);
                    if (context.mounted) {
                      context.go(AppRoutes.videoAnalysis);
                    }
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: reportAsync.when(
        data: (report) {
          if (report == null) {
            return Center(child: Text(context.tr('No report available.')));
          }

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Banner Card
                Container(
                  width: double.infinity,
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withAlpha(50)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('Sport: {sportName}', {'sportName': '${report.sportName}'}),
                            style: AppTypography.h3
                                .copyWith(color: AppColors.primary),
                          ),
                          Text(
                            'Analysis: ${report.analysisType.replaceAll('_', ' ').toUpperCase()}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                      if (report.overallScore != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            context.tr('Score: {formatted}', {'formatted': '${report.overallScore!.formatted}'}),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                AppSpacing.gapMd,

                // Quality Check Banner
                QualityWarningWidget(message: report.videoQualityMessage),

                // Overall Summary
                Text(context.tr('Overall Summary'), style: AppTypography.h2),
                AppSpacing.gapSm,
                Text(report.summary, style: AppTypography.bodyMedium),
                AppSpacing.gapLg,

                // Key Observations
                RecommendationCardWidget(
                  title: context.tr('Key Technical Observations'),
                  items: report.keyObservations,
                  icon: Icons.search_rounded,
                ),
                AppSpacing.gapMd,

                // Biomechanical Metrics Section
                Text(context.tr('Computer Vision Metrics'), style: AppTypography.h2),
                AppSpacing.gapSm,
                ...report.metrics.map((m) => MetricsCardWidget(metric: m)),
                AppSpacing.gapMd,

                // Strengths & Areas to Improve
                RecommendationCardWidget(
                  title: context.tr('Strengths'),
                  items: report.strengths,
                  icon: Icons.thumb_up_alt_rounded,
                ),
                RecommendationCardWidget(
                  title: context.tr('Areas to Improve'),
                  items: report.areasToImprove,
                  icon: Icons.build_rounded,
                ),
                RecommendationCardWidget(
                  title: context.tr('Recommended Practice Drills'),
                  items: report.recommendedDrills,
                  icon: Icons.fitness_center_rounded,
                ),
                AppSpacing.gapLg,

                // Request Coach Review Card
                Container(
                  width: double.infinity,
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.sports_rounded,
                              color: Colors.orange),
                          AppSpacing.gapSm,
                          Text(context.tr('Want Expert Human Feedback?'),
                              style: AppTypography.h3),
                        ],
                      ),
                      AppSpacing.gapSm,
                      Text(
                        context.tr('Share this AI analysis with a verified sports coach to get personalized training advice.'),
                        style: AppTypography.caption,
                      ),
                      AppSpacing.gapMd,
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade800,
                        ),
                        icon: const Icon(Icons.send_rounded),
                        label: Text(context.tr('Request Coach Review')),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) =>
                                CoachReviewModalWidget(sessionId: sessionId),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapLg,

                // Legal / Product positioning disclaimer
                Center(
                  child: Text(
                    context.tr('Informational Training Aid: AI analysis provides technical performance observations. It is not medical advice, injury diagnosis, or a guarantee of professional performance.'),
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                ),
                AppSpacing.gapLg,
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
