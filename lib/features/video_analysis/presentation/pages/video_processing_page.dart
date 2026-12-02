import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoProcessingPage extends ConsumerWidget {
  final String sessionId;

  const VideoProcessingPage({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobAsync = ref.watch(analysisProcessingNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('AI Analysis Processing')),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: AppSpacing.insetAllLg,
        child: jobAsync.when(
          data: (job) {
            if (job == null) {
              return Center(child: Text(context.tr('Initializing Analysis...')));
            }

            final progress = job.progress;
            final isCompleted = job.status == JobStatus.completed;
            final isFailed = job.status == JobStatus.failed;

            if (isCompleted) {
              Future.microtask(() {
                if (context.mounted) {
                  context.go(
                    AppRoutes.videoAnalysisReport.replaceAll(':id', sessionId),
                  );
                }
              });
            }

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: isFailed
                      ? AppColors.error.withAlpha(20)
                      : AppColors.primary.withAlpha(20),
                  child: Icon(
                    isFailed
                        ? Icons.error_outline_rounded
                        : Icons.auto_awesome_rounded,
                    size: 44,
                    color: isFailed ? AppColors.error : AppColors.primary,
                  ),
                ),
                AppSpacing.gapLg,
                Text(
                  isFailed ? context.tr('Analysis Failed') : context.tr('Analyzing Sports Video...'),
                  style: AppTypography.h2,
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapSm,
                Text(
                  isFailed
                      ? (job.errorCode ??
                          'Insufficient video quality or format error.')
                      : context.tr('Running Computer Vision pose keypoint extraction and AI performance interpretation pipeline.'),
                  style: AppTypography.caption,
                  textAlign: TextAlign.center,
                ),
                AppSpacing.gapLg,

                // Progress Bar
                if (!isFailed) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary),
                    ),
                  ),
                  AppSpacing.gapSm,
                  Text(
                    context.tr('{toStringAsFixed}% Completed', {'toStringAsFixed': '${(progress * 100).toStringAsFixed(0)}'}),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  AppSpacing.gapLg,
                  // Pipeline Steps
                  _buildStepTile(
                    title: context.tr('1. Video Ingestion & Frame Sampling'),
                    isDone: progress >= 0.15,
                    isActive: progress < 0.15,
                  ),
                  _buildStepTile(
                    title: context.tr('2. Pose & Keypoint Biomechanics Extraction'),
                    isDone: progress >= 0.45,
                    isActive: progress >= 0.15 && progress < 0.45,
                  ),
                  _buildStepTile(
                    title: context.tr('3. Technical Metric & AI Interpretation'),
                    isDone: progress >= 0.80,
                    isActive: progress >= 0.45 && progress < 0.80,
                  ),
                  _buildStepTile(
                    title: context.tr('4. Final Performance Report Generation'),
                    isDone: progress >= 1.0,
                    isActive: progress >= 0.80 && progress < 1.0,
                  ),
                ],

                if (isFailed) ...[
                  AppSpacing.gapLg,
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.videoAnalysis),
                    child: Text(context.tr('Return to Home')),
                  ),
                ],
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
        ),
      ),
    );
  }

  Widget _buildStepTile({
    required String title,
    required bool isDone,
    required bool isActive,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(
            isDone
                ? Icons.check_circle_rounded
                : (isActive
                    ? Icons.sync_rounded
                    : Icons.radio_button_unchecked_rounded),
            color: isDone
                ? Colors.green
                : (isActive ? AppColors.primary : Colors.grey),
            size: 20,
          ),
          AppSpacing.gapSm,
          Text(
            title,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isDone || isActive ? Colors.black : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
