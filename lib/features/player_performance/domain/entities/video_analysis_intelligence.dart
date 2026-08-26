enum AnalysisType {
  technique,
  movement,
  form,
  timing,
  footwork,
  sportSpecific,
}

enum VideoPrivacyLevel {
  private,
  sharedWithCoach,
  academy,
  tournament,
}

enum SharePermission {
  view,
  comment,
}

class VideoMoment {
  final String id;
  final String analysisId;
  final double timestampSeconds;
  final double durationSeconds;
  final String type; // preparation, impact, follow-through
  final String title;
  final String description;

  const VideoMoment({
    required this.id,
    required this.analysisId,
    required this.timestampSeconds,
    required this.durationSeconds,
    required this.type,
    required this.title,
    required this.description,
  });
}

class PoseFrame {
  final double timestampSeconds;
  final Map<String, List<double>> landmarks; // e.g. {"left_elbow": [x, y, z]}
  final double confidence;

  const PoseFrame({
    required this.timestampSeconds,
    required this.landmarks,
    required this.confidence,
  });
}

class VideoCoachReview {
  final String id;
  final String analysisId;
  final String coachId;
  final String coachName;
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VideoCoachReview({
    required this.id,
    required this.analysisId,
    required this.coachId,
    required this.coachName,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
  });
}

class VideoPrivacySettings {
  final String videoId;
  final VideoPrivacyLevel privacy;
  final List<String> allowedCoachIds;

  const VideoPrivacySettings({
    required this.videoId,
    this.privacy = VideoPrivacyLevel.private,
    this.allowedCoachIds = const [],
  });
}

class VideoShare {
  final String id;
  final String videoId;
  final String playerId;
  final String targetType; // coach, academy, tournament
  final String targetId;
  final SharePermission permission;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const VideoShare({
    required this.id,
    required this.videoId,
    required this.playerId,
    required this.targetType,
    required this.targetId,
    required this.permission,
    required this.createdAt,
    this.expiresAt,
  });
}

class VideoAnalysis {
  final String id;
  final String videoId;
  final String playerId;
  final String sportId;
  final AnalysisType analysisType;
  final String status; // completed, processing
  final String summary;
  final Map<String, dynamic> metrics;
  final double confidence;
  final DateTime createdAt;
  final List<VideoMoment> moments;
  final List<VideoCoachReview> coachReviews;
  final VideoPrivacyLevel privacy;

  const VideoAnalysis({
    required this.id,
    required this.videoId,
    required this.playerId,
    required this.sportId,
    required this.analysisType,
    required this.status,
    required this.summary,
    required this.metrics,
    required this.confidence,
    required this.createdAt,
    this.moments = const [],
    this.coachReviews = const [],
    this.privacy = VideoPrivacyLevel.private,
  });
}
