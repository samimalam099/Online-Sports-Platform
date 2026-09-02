class VideoHighlight {
  final String id;
  final String videoId;
  final Duration startTime;
  final Duration endTime;
  final String eventType;
  final String label;

  const VideoHighlight({
    required this.id,
    required this.videoId,
    required this.startTime,
    required this.endTime,
    required this.eventType,
    required this.label,
  });

  Duration get duration => endTime - startTime;

  String get formattedRange {
    final startSec =
        startTime.inSeconds.remainder(60).toString().padLeft(2, '0');
    final endSec = endTime.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${startTime.inMinutes}:$startSec - ${endTime.inMinutes}:$endSec';
  }
}
