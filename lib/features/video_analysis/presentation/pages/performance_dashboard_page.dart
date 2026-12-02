import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class PerformanceDashboardPage extends ConsumerWidget {
  final String playerId;

  const PerformanceDashboardPage({
    super.key,
    this.playerId = 'player_1',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(userVideosProvider(playerId));
    final snapshotsAsync = ref.watch(performanceSnapshotsProvider(playerId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Performance Intelligence')),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: context.tr('Performance History'),
            onPressed: () =>
                Navigator.pushNamed(context, '/performance/history'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Header Card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          child: Icon(Icons.person, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Rahul Sharma'),
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              context.tr('Cricket & Football Performance Profile'),
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildHeaderStat('88.5', 'Latest Swing Score'),
                        _buildHeaderStat('3', 'Videos Analyzed'),
                        _buildHeaderStat('+10.5%', 'Monthly Growth'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Performance Trends Section
            Text(
              context.tr('Performance Metric Trends'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            snapshotsAsync.when(
              data: (snapshots) {
                if (snapshots.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                          context.tr('No historical performance snapshots recorded yet.')),
                    ),
                  );
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          snapshots.first.metric,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        ...snapshots.map((s) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${s.createdAt.day}/${s.createdAt.month}/${s.createdAt.year}',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                  Text(
                                    context.tr('{toStringAsFixed} pt', {'toStringAsFixed': '${s.value.toStringAsFixed(1)}'}),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        const Divider(),
                        Text(
                          context.tr('AI Trend Insight: "Your recent videos show consistent improvement in bat swing timing over the past 3 sessions."'),
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 12,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, s) => Text(context.tr('Error loading metrics: {err}', {'err': '$err'})),
            ),
            const SizedBox(height: 24),

            // Action Quick Links
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/videos/upload'),
                    icon: const Icon(Icons.upload_file),
                    label: Text(context.tr('Upload Video')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/videos'),
                    icon: const Icon(Icons.video_library),
                    label: Text(context.tr('My Videos')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Analysis List
            Text(
              context.tr('Recent Analysis Sessions'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            videosAsync.when(
              data: (videos) {
                if (videos.isEmpty) {
                  return Center(child: Text(context.tr('No videos uploaded yet.')));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: videos.length,
                  itemBuilder: (context, index) {
                    final video = videos[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.play_circle_fill,
                            color: Colors.green, size: 36),
                        title: Text(video.title,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            '${video.sportId.toUpperCase()} • ${video.duration.inSeconds}s • ${video.visibility.name}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                            context, '/video-analysis/${video.id}'),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, s) => Text(context.tr('Error loading videos: {err}', {'err': '$err'})),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderStat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
