import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/video_analysis_providers.dart';
import '../widgets/video_player_preview_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoUploadPreviewPage extends ConsumerStatefulWidget {
  const VideoUploadPreviewPage({super.key});

  @override
  ConsumerState<VideoUploadPreviewPage> createState() =>
      _VideoUploadPreviewPageState();
}

class _VideoUploadPreviewPageState
    extends ConsumerState<VideoUploadPreviewPage> {
  void _selectMockVideo() {
    ref.read(selectedVideoStateProvider.notifier).state =
        SelectedVideoState(
      filePath: 'storage/samples/sports_sample.mp4',
      fileName: 'tennis_serve_attempt1.mp4',
      mimeType: 'video/mp4',
      sizeBytes: 18500000,
      durationSeconds: 14.2,
      videoAssetId: 'asset_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final videoState = ref.watch(selectedVideoStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Upload & Preview Video')),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Step 1: Choose Video File'), style: AppTypography.h2),
            AppSpacing.gapXs,
            Text(
              context.tr('Supported formats: MP4, MOV, WebM. Max size: 100MB.'),
              style: AppTypography.caption,
            ),
            AppSpacing.gapMd,
            if (videoState == null) ...[
              // Selection Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.photo_library_rounded, size: 28),
                      label: Text(context.tr('Gallery')),
                      onPressed: _selectMockVideo,
                    ),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.folder_open_rounded, size: 28),
                      label: Text(context.tr('File Picker')),
                      onPressed: _selectMockVideo,
                    ),
                  ),
                ],
              ),
              AppSpacing.gapLg,
              Center(
                child: Container(
                  padding: AppSpacing.insetAllLg,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_upload_outlined,
                          size: 48, color: AppColors.primary),
                      AppSpacing.gapSm,
                      Text(
                        context.tr('No video selected yet'),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      AppSpacing.gapXs,
                      Text(
                        context.tr('Tap Gallery or File Picker to choose your sports performance clip.'),
                        style: AppTypography.caption,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              // Video Player Preview Box
              VideoPlayerPreviewWidget(
                fileName: videoState.fileName ?? 'video.mp4',
                durationSeconds: videoState.durationSeconds ?? 0.0,
                sizeBytes: videoState.sizeBytes ?? 0,
              ),
              AppSpacing.gapMd,

              // File Metadata Card
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('File Name:'), style: AppTypography.caption),
                          Text(videoState.fileName ?? 'video.mp4',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Format / MIME:'), style: AppTypography.caption),
                          Text(videoState.mimeType ?? context.tr('video/mp4'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Duration:'), style: AppTypography.caption),
                          Text(context.tr('{durationSeconds} seconds', {'durationSeconds': '${videoState.durationSeconds}'}),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.gapLg,

              // Action Buttons
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      ref.read(selectedVideoStateProvider.notifier).state =
                          null;
                    },
                    child: Text(context.tr('Change Video')),
                  ),
                  AppSpacing.gapMd,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        context.push(AppRoutes.videoAnalysisSelectSport);
                      },
                      child: Text(context.tr('Continue to Sport Selection')),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
