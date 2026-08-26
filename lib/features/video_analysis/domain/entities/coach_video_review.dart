import 'video_analysis_enums.dart';

class CoachVideoReview {
  final String id;
  final String videoAnalysisId;
  final String coachId;
  final String coachName;
  final String? coachImage;
  final String comment;
  final DateTime createdAt;
  final CoachReviewStatus status;

  const CoachVideoReview({
    required this.id,
    required this.videoAnalysisId,
    required this.coachId,
    required this.coachName,
    this.coachImage,
    required this.comment,
    required this.createdAt,
    required this.status,
  });
}
