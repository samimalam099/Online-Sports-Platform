class VideoEvent {
  final String id;
  final String videoId;
  final Duration timestamp;
  final String type; // e.g. 'swing', 'shot', 'pass', 'goal', 'serve', 'jump'
  final double confidence; // 0.0 to 1.0
  final Map<String, dynamic> metadata;

  const VideoEvent({
    required this.id,
    required this.videoId,
    required this.timestamp,
    required this.type,
    required this.confidence,
    this.metadata = const {},
  });

  String get formattedTimestamp {
    final minutes =
        timestamp.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds =
        timestamp.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
