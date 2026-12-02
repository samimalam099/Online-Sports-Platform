import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../providers/video_analysis_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class VideoAnalysisResultPage extends ConsumerStatefulWidget {
  final String videoId;

  const VideoAnalysisResultPage({
    super.key,
    required this.videoId,
  });

  @override
  ConsumerState<VideoAnalysisResultPage> createState() =>
      _VideoAnalysisResultPageState();
}

class _VideoAnalysisResultPageState
    extends ConsumerState<VideoAnalysisResultPage> {
  Duration _currentPlaybackPosition = Duration.zero;

  void _jumpToTimestamp(Duration timestamp) {
    setState(() {
      _currentPlaybackPosition = timestamp;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Video playback jumped to {inSeconds}s', {'inSeconds': '${timestamp.inSeconds}'})),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final videoAsync = ref.watch(playerVideoDetailProvider(widget.videoId));
    final eventsAsync = ref.watch(videoEventsProvider(widget.videoId));
    final highlightsAsync = ref.watch(videoHighlightsProvider(widget.videoId));
    final coachReviewsAsync = ref.watch(coachReviewsProvider(widget.videoId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Analysis & Breakdown')),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: context.tr('Share with Coach'),
            onPressed: () =>
                Navigator.pushNamed(context, '/videos/${widget.videoId}/share'),
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: context.tr('Privacy Controls'),
            onPressed: () => Navigator.pushNamed(
                context, '/videos/${widget.videoId}/privacy'),
          ),
        ],
      ),
      body: videoAsync.when(
        data: (video) {
          final vid = video ??
              PlayerVideo(
                id: widget.videoId,
                ownerId: 'player_1',
                sportId: 'cricket',
                title: context.tr('Cover Drive Practice'),
                description: context.tr('Side view stroke analysis'),
                storageReference: 'videos/vid_101.mp4',
                thumbnailReference: 'thumbnails/vid_101.jpg',
                duration: const Duration(seconds: 15),
                fileSize: 18 * 1024 * 1024,
                visibility: VideoVisibility.private,
                status: PlayerVideoStatus.completed,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video Player Container
                Container(
                  height: 220,
                  width: double.infinity,
                  color: Colors.black,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.play_circle_fill,
                          size: 64, color: Colors.white70),
                      Positioned(
                        bottom: 12,
                        left: 16,
                        child: Text(
                          context.tr('Playback: {inSeconds}s / {inSeconds2}s', {'inSeconds': '${_currentPlaybackPosition.inSeconds}', 'inSeconds2': '${vid.duration.inSeconds}'}),
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vid.title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('Sport: {toUpperCase} • Visibility: {name}', {'toUpperCase': '${vid.sportId.toUpperCase()}', 'name': '${vid.visibility.name}'}),
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),

                      // Timeline Events Section
                      Text(
                        context.tr('Detected Timeline Events'),
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      eventsAsync.when(
                        data: (events) {
                          if (events.isEmpty) {
                            return Text(context.tr('No timeline events detected.'));
                          }
                          return SizedBox(
                            height: 44,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: events.length,
                              itemBuilder: (context, index) {
                                final evt = events[index];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: ActionChip(
                                    avatar: const Icon(Icons.flag,
                                        size: 16, color: Colors.green),
                                    label: Text(
                                        '${evt.type.toUpperCase()} @ ${evt.formattedTimestamp}'),
                                    onPressed: () =>
                                        _jumpToTimestamp(evt.timestamp),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (e, s) => Text(context.tr('Error loading events: {e}', {'e': '$e'})),
                      ),
                      const SizedBox(height: 20),

                      // Highlights Section
                      Text(
                        context.tr('Key Highlights & Recommended Clips'),
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      highlightsAsync.when(
                        data: (highlights) {
                          if (highlights.isEmpty) {
                            return Text(
                                context.tr('No highlight suggestions generated.'));
                          }
                          return Column(
                            children: highlights.map((hl) {
                              return ListTile(
                                leading:
                                    const Icon(Icons.star, color: Colors.amber),
                                title: Text(hl.label,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle:
                                    Text(context.tr('Clip range: {formattedRange}', {'formattedRange': '${hl.formattedRange}'})),
                                trailing: IconButton(
                                  icon: const Icon(Icons.play_arrow,
                                      color: Colors.green),
                                  onPressed: () =>
                                      _jumpToTimestamp(hl.startTime),
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (e, s) => Text(context.tr('Error loading highlights: {e}', {'e': '$e'})),
                      ),
                      const SizedBox(height: 20),

                      // AI Explanation & Metrics
                      Card(
                        elevation: 2,
                        color: Colors.blue.shade50,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.auto_awesome, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text(
                                    context.tr('AI Analysis Explanation'),
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.blue),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                context.tr('Estimated from video: High backswing initiation with clean follow-through. Head stability was maintained throughout the stroke phase.'),
                                style: TextStyle(color: Colors.black87),
                              ),
                              SizedBox(height: 8),
                              Text(
                                context.tr('Note: Performance metrics are video-estimated model suggestions for skill development and do not constitute medical advice.'),
                                style: TextStyle(
                                    fontSize: 11,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Coach Feedback Section
                      Text(
                        context.tr('Coach Feedback & Review'),
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      coachReviewsAsync.when(
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return OutlinedButton.icon(
                              onPressed: () => Navigator.pushNamed(
                                  context, '/videos/${widget.videoId}/share'),
                              icon: const Icon(Icons.person_add),
                              label: Text(context.tr('Share with Coach for Review')),
                            );
                          }
                          return Column(
                            children: reviews.map((rev) {
                              return Card(
                                child: ListTile(
                                  leading: const Icon(Icons.rate_review,
                                      color: Colors.purple),
                                  title: Text(rev.coachName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(rev.comments),
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (e, s) =>
                            Text(context.tr('Error loading coach reviews: {e}', {'e': '$e'})),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text(context.tr('Error loading video details: {e}', {'e': '$e'}))),
      ),
    );
  }
}
