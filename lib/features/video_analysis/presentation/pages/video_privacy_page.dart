import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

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
        title: const Text('Video Privacy Controls'),
      ),
      body: videoAsync.when(
        data: (video) {
          if (video == null) {
            return const Center(child: Text('Video not found.'));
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
                        'Current Privacy: ${video.visibility.name.toUpperCase()}'),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Change Video Visibility',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                RadioListTile<VideoVisibility>(
                  title: const Text('Private (Only Me)'),
                  subtitle: const Text(
                      'Strictly private. No coach or team member can view.'),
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
                  title: const Text('Coach Shared'),
                  subtitle:
                      const Text('Visible to assigned coaches for review.'),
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
                const Text(
                  'Revoke Active Access',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.person_off, color: Colors.red),
                  title: const Text('Revoke Coach Access'),
                  subtitle: const Text(
                      'Instantly removes playback & review rights for coach_1'),
                  onTap: () async {
                    final repo = ref.read(playerVideoRepositoryProvider);
                    await repo.revokeAccess(videoId, 'coach_1');
                    await repo.updateVideoVisibility(
                        videoId, VideoVisibility.private);
                    ref.invalidate(playerVideoDetailProvider(videoId));

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Coach access revoked. Video reset to Private.')),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
