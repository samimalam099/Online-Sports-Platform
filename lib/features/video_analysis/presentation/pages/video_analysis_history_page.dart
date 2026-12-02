import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoAnalysisHistoryPage extends ConsumerStatefulWidget {
  const VideoAnalysisHistoryPage({super.key});

  @override
  ConsumerState<VideoAnalysisHistoryPage> createState() =>
      _VideoAnalysisHistoryPageState();
}

class _VideoAnalysisHistoryPageState
    extends ConsumerState<VideoAnalysisHistoryPage> {
  String? _filterSportId;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(
      videoAnalysisHistoryProvider(
          (sportId: _filterSportId, analysisType: null)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('My Analysis History')),
        actions: [
          IconButton(
            icon: const Icon(Icons.trending_up_rounded),
            onPressed: () => context.push(AppRoutes.videoAnalysisProgress),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Row
          Padding(
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                const Icon(Icons.filter_list_rounded, color: AppColors.primary),
                AppSpacing.gapSm,
                Text(context.tr('Sport Filter:'), style: AppTypography.bodyMedium),
                AppSpacing.gapSm,
                DropdownButton<String?>(
                  value: _filterSportId,
                  hint: Text(context.tr('All Sports')),
                  items: [
                    DropdownMenuItem(value: null, child: Text(context.tr('All Sports'))),
                    DropdownMenuItem(value: 'tennis', child: Text(context.tr('Tennis'))),
                    DropdownMenuItem(value: 'cricket', child: Text(context.tr('Cricket'))),
                    DropdownMenuItem(
                        value: 'football', child: Text(context.tr('Football'))),
                    DropdownMenuItem(
                        value: 'badminton', child: Text(context.tr('Badminton'))),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _filterSportId = val;
                    });
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // History Sessions List
          Expanded(
            child: historyAsync.when(
              data: (sessions) {
                if (sessions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.video_library_outlined,
                            size: 64, color: Colors.grey),
                        AppSpacing.gapMd,
                        Text(context.tr('No Video Analyses Found'),
                            style: AppTypography.h2),
                        AppSpacing.gapXs,
                        Text(
                          context.tr('Upload a sports video to get your first AI performance report.'),
                          style: AppTypography.caption,
                        ),
                        AppSpacing.gapLg,
                        ElevatedButton.icon(
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(context.tr('Upload Video')),
                          onPressed: () =>
                              context.push(AppRoutes.videoAnalysisUpload),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: AppSpacing.insetAllMd,
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final s = sessions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withAlpha(20),
                          child: const Icon(Icons.movie_rounded,
                              color: AppColors.primary),
                        ),
                        title: Text(
                          '${s.sportId.toUpperCase()} • ${s.analysisType.replaceAll('_', ' ').toUpperCase()}',
                          style: AppTypography.h3,
                        ),
                        subtitle: Text(
                          context.tr('Date: {substring} • Status: {name}', {'substring': '${s.createdAt.toString().substring(0, 10)}', 'name': '${s.status.name}'}),
                          style: AppTypography.caption,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          context.push(
                            AppRoutes.videoAnalysisReport
                                .replaceAll(':id', s.id),
                          );
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }
}
