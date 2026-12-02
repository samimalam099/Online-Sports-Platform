import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoPrivacyPage extends ConsumerWidget {
  final String videoId;

  const VideoPrivacyPage({
    super.key,
    required this.videoId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoAsync = ref.watch(playerVideoDetailProvider(videoId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Video Privacy Controls')),
      ),
      body: videoAsync.when(
        data: (video) {
          if (video == null) {
            return Center(child: Text(context.tr('Video not found.')));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: ListTile(
                    title: Text(video.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        context.tr('Current Privacy: {toUpperCase}', {'toUpperCase': '${video.visibility.name.toUpperCase()}'})),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.tr('Change Video Visibility'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                RadioListTile<VideoVisibility>(
                  title: Text(context.tr('Private (Only Me)')),
                  subtitle: Text(
                      context.tr('Strictly private. No coach or team member can view.')),
                  value: VideoVisibility.private,
                  groupValue: video.visibility,
                  onChanged: (val) async {
                    if (val == null) return;
                    final repo = ref.read(playerVideoRepositoryProvider);
                    await repo.updateVideoVisibility(videoId, val);
                    ref.invalidate(playerVideoDetailProvider(videoId));
                  },
                ),
                RadioListTile<VideoVisibility>(
                  title: Text(context.tr('Coach Shared')),
                  subtitle:
                      Text(context.tr('Visible to assigned coaches for review.')),
                  value: VideoVisibility.coachShared,
                  groupValue: video.visibility,
                  onChanged: (val) async {
                    if (val == null) return;
                    final repo = ref.read(playerVideoRepositoryProvider);
                    await repo.updateVideoVisibility(videoId, val);
                    ref.invalidate(playerVideoDetailProvider(videoId));
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  context.tr('Revoke Active Access'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.person_off, color: Colors.red),
                  title: Text(context.tr('Revoke Coach Access')),
                  subtitle: Text(
                      context.tr('Instantly removes playback & review rights for coaches')),
                  onTap: () async {
                    final repo = ref.read(playerVideoRepositoryProvider);
                    await repo.revokeAccess(videoId, '');
                    await repo.updateVideoVisibility(
                        videoId, VideoVisibility.private);
                    ref.invalidate(playerVideoDetailProvider(videoId));

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                context.tr('Coach access revoked. Video reset to Private.'))),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text(context.tr('Error: {e}', {'e': '$e'}))),
      ),
    );
  }
}
