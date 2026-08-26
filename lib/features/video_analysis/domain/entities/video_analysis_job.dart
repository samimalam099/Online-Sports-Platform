import 'video_analysis_enums.dart';

class VideoAnalysisJob {
  final String id;
  final String sessionId;
  final String videoId;
  final JobStatus status;
  final double progress; // 0.0 to 1.0
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? errorCode;
  final DateTime createdAt;

  const VideoAnalysisJob({
    required this.id,
    required this.sessionId,
    required this.videoId,
    required this.status,
    this.progress = 0.0,
    this.startedAt,
    this.completedAt,
    this.errorCode,
    required this.createdAt,
  });

  VideoAnalysisJob copyWith({
    JobStatus? status,
    double? progress,
    DateTime? startedAt,
    DateTime? completedAt,
    String? errorCode,
  }) {
    return VideoAnalysisJob(
      id: id,
      sessionId: sessionId,
      videoId: videoId,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      errorCode: errorCode ?? this.errorCode,
      createdAt: createdAt,
    );
  }
}
