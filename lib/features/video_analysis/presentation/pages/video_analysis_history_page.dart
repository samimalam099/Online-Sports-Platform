import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/video_analysis_providers.dart';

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
        title: const Text('My Analysis History'),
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
                Text('Sport Filter:', style: AppTypography.bodyMedium),
                AppSpacing.gapSm,
                DropdownButton<String?>(
                  value: _filterSportId,
                  hint: const Text('All Sports'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All Sports')),
                    DropdownMenuItem(value: 'tennis', child: Text('Tennis')),
                    DropdownMenuItem(value: 'cricket', child: Text('Cricket')),
                    DropdownMenuItem(
                        value: 'football', child: Text('Football')),
                    DropdownMenuItem(
                        value: 'badminton', child: Text('Badminton')),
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
                        Text('No Video Analyses Found',
                            style: AppTypography.h2),
                        AppSpacing.gapXs,
                        Text(
                          'Upload a sports video to get your first AI performance report.',
                          style: AppTypography.caption,
                        ),
                        AppSpacing.gapLg,
                        ElevatedButton.icon(
                          icon: const Icon(Icons.upload_file_rounded),
                          label: const Text('Upload Video'),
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
                          'Date: ${s.createdAt.toString().substring(0, 10)} • Status: ${s.status.name}',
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
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
