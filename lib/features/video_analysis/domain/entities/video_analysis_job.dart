import 'video_analysis_enums.dart';

class VideoAnalysisJob {
  final String id;
  final String videoId;
  final String _sessionId;
  final String playerId;
  final String sportId;
  final JobStatus status;
  final double progress; // 0.0 to 100.0
  final String? errorCode;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? startedAt;

  const VideoAnalysisJob({
    required this.id,
    required this.videoId,
    String? sessionId,
    this.playerId = 'player_1',
    this.sportId = 'cricket',
    required this.status,
    required this.progress,
    this.errorCode,
    required this.createdAt,
    this.completedAt,
    this.startedAt,
  }) : _sessionId = sessionId ?? videoId;

  String get sessionId => _sessionId;

  bool get isCompleted => status == JobStatus.completed;
  bool get isFailed => status == JobStatus.failed;
  bool get isProcessing =>
      status == JobStatus.processing || status == JobStatus.queued;

  VideoAnalysisJob copyWith({
    String? id,
    String? videoId,
    String? sessionId,
    String? playerId,
    String? sportId,
    JobStatus? status,
    double? progress,
    String? errorCode,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? startedAt,
  }) {
    return VideoAnalysisJob(
      id: id ?? this.id,
      videoId: videoId ?? this.videoId,
      sessionId: sessionId ?? _sessionId,
      playerId: playerId ?? this.playerId,
      sportId: sportId ?? this.sportId,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorCode: errorCode ?? this.errorCode,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      startedAt: startedAt ?? this.startedAt,
    );
  }
}
