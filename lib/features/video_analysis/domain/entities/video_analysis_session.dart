import 'video_analysis_enums.dart';

class VideoAnalysisSession {
  final String id;
  final String userId;
  final String sportId;
  final String analysisType;
  final String videoId;
  final SessionStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VideoAnalysisSession({
    required this.id,
    required this.userId,
    required this.sportId,
    required this.analysisType,
    required this.videoId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  VideoAnalysisSession copyWith({
    SessionStatus? status,
    DateTime? updatedAt,
  }) {
    return VideoAnalysisSession(
      id: id,
      userId: userId,
      sportId: sportId,
      analysisType: analysisType,
      videoId: videoId,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
