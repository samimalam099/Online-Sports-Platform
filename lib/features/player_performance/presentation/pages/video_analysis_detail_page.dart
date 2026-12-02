import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/player_performance_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoAnalysisDetailPage extends ConsumerStatefulWidget {
  final String videoId;

  const VideoAnalysisDetailPage({super.key, required this.videoId});

  @override
  ConsumerState<VideoAnalysisDetailPage> createState() =>
      _VideoAnalysisDetailPageState();
}

class _VideoAnalysisDetailPageState
    extends ConsumerState<VideoAnalysisDetailPage> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analysisAsync =
        ref.watch(videoAnalysisDetailProvider(widget.videoId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('AI Video Performance Analysis')),
        actions: [
          IconButton(
            icon: const Icon(Icons.security_rounded),
            tooltip: context.tr('Privacy Settings'),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content:
                        Text(context.tr('Privacy: Shared only with authorized coaches.'))),
              );
            },
          ),
        ],
      ),
      body: analysisAsync.when(
        data: (analysis) {
          if (analysis == null) {
            return Center(
                child: Text(context.tr('No analysis found for this video.')));
          }

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video Container Preview
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.play_circle_fill_rounded,
                          size: 64, color: AppColors.primary),
                      Positioned(
                        bottom: 8,
                        left: 12,
                        child: Text(
                          context.tr('Pose Landmark Overlay Active'),
                          style: AppTypography.caption.copyWith(
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                AppSpacing.gapLg,

                // AI Summary Section
                Text(context.tr('AI Performance Observation'),
                    style: AppTypography.heading3),
                AppSpacing.gapSm,
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Text(analysis.summary, style: AppTypography.body1),
                  ),
                ),

                AppSpacing.gapLg,

                // Detected Metrics
                Text(context.tr('Detected Skill Metrics'), style: AppTypography.heading3),
                AppSpacing.gapSm,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: analysis.metrics.entries.map((e) {
                    return Chip(
                      avatar: const Icon(Icons.analytics_rounded, size: 16),
                      label: Text('${e.key}: ${e.value}'),
                    );
                  }).toList(),
                ),

                AppSpacing.gapLg,

                // Key Moments Timeline
                Text(context.tr('Key Video Moments'), style: AppTypography.heading3),
                AppSpacing.gapSm,

                ...analysis.moments.map((moment) {
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withAlpha(30),
                        child: Text('${moment.timestampSeconds.toInt()}s',
                            style: AppTypography.caption.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary)),
                      ),
                      title: Text(moment.title),
                      subtitle: Text(moment.description),
                      trailing: IconButton(
                        icon: const Icon(Icons.play_arrow_rounded),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    context.tr('Jumping video to {timestampSeconds}s', {'timestampSeconds': '${moment.timestampSeconds}'}))),
                          );
                        },
                      ),
                    ),
                  );
                }),

                AppSpacing.gapLg,

                // Coach Feedback Section
                Text(context.tr('Coach Feedback & Reviews'), style: AppTypography.heading3),
                AppSpacing.gapSm,

                ...analysis.coachReviews.map((review) {
                  return Card(
                    child: Padding(
                      padding: AppSpacing.insetAllMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 14,
                                backgroundColor: AppColors.primary,
                                child: Icon(Icons.sports_rounded,
                                    size: 16, color: Colors.white),
                              ),
                              AppSpacing.gapSm,
                              Text(review.coachName,
                                  style: AppTypography.subtitle2),
                            ],
                          ),
                          AppSpacing.gapSm,
                          Text(review.comment, style: AppTypography.body2),
                        ],
                      ),
                    ),
                  );
                }),

                AppSpacing.gapMd,

                // Add Coach Review Input
                TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: context.tr('Add authorized coach comment...'),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: AppColors.primary),
                      onPressed: () async {
                        if (_commentController.text.trim().isNotEmpty) {
                          final dataSource =
                              ref.read(playerPerformanceDataSourceProvider);
                          final user = ref.read(currentUserProvider);
                          await dataSource.addCoachReview(
                            analysisId: analysis.id,
                            coachId: user?.id ?? '',
                            coachName: user?.name ?? 'Coach',
                            comment: _commentController.text.trim(),
                          );
                          _commentController.clear();
                          ref.invalidate(
                              videoAnalysisDetailProvider(widget.videoId));
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading analysis: {err}', {'err': '$err'}))),
      ),
    );
  }
}
