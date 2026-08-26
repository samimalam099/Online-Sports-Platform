enum JobStatus {
  queued,
  processing,
  completed,
  failed,
}

class VideoProcessingJob {
  final String id;
  final String videoId;
  final JobStatus status;
  final double progress; // 0.0 to 1.0
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? error;

  const VideoProcessingJob({
    required this.id,
    required this.videoId,
    required this.status,
    required this.progress,
    required this.startedAt,
    this.completedAt,
    this.error,
  });

  bool get isCompleted => status == JobStatus.completed;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'videoId': videoId,
      'status': status.name,
      'progress': progress,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'error': error,
    };
  }

  factory VideoProcessingJob.fromJson(Map<String, dynamic> json) {
    return VideoProcessingJob(
      id: json['id'] as String? ?? '',
      videoId: json['videoId'] as String? ?? '',
      status: JobStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => JobStatus.completed,
      ),
      progress: (json['progress'] as num?)?.toDouble() ?? 1.0,
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      error: json['error'] as String?,
    );
  }
}
