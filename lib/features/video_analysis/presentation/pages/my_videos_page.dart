import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/video_analysis_providers.dart';

class MyVideosPage extends ConsumerWidget {
  final String userId;

  const MyVideosPage({
    super.key,
    this.userId = 'player_1',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(userVideosProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Analysis Videos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_a_photo),
            onPressed: () => Navigator.pushNamed(context, '/videos/upload'),
          ),
        ],
      ),
      body: videosAsync.when(
        data: (videos) {
          if (videos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.video_library_outlined,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No sports performance videos found.',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/videos/upload'),
                    child: const Text('Upload Your First Video'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12.0),
                child: ListTile(
                  leading: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.movie, color: Colors.grey),
                      ),
                      const Icon(Icons.play_circle_fill, color: Colors.white),
                    ],
                  ),
                  title: Text(video.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${video.sportId.toUpperCase()} • ${video.fileSizeInMB.toStringAsFixed(1)} MB'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (val) async {
                      if (val == 'privacy') {
                        Navigator.pushNamed(
                            context, '/videos/${video.id}/privacy');
                      } else if (val == 'share') {
                        Navigator.pushNamed(
                            context, '/videos/${video.id}/share');
                      } else if (val == 'delete') {
                        final repo = ref.read(playerVideoRepositoryProvider);
                        await repo.deletePlayerVideo(video.id);
                        ref.invalidate(userVideosProvider(userId));
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                          value: 'privacy', child: Text('Privacy Controls')),
                      const PopupMenuItem(
                          value: 'share', child: Text('Share with Coach')),
                      const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete Video',
                              style: TextStyle(color: Colors.red))),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(
                      context, '/video-analysis/${video.id}'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, s) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
