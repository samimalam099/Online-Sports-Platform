import 'video_analysis_enums.dart';

class CoachVideoReview {
  final String id;
  final String videoId;
  final String coachId;
  final String coachName;
  final String comments;
  final DateTime createdAt;
  final CoachReviewStatus status;

  CoachVideoReview({
    required this.id,
    String? videoId,
    String? videoAnalysisId,
    required this.coachId,
    required this.coachName,
    String? comments,
    String? comment,
    required this.createdAt,
    this.status = CoachReviewStatus.completed,
  })  : videoId = videoId ?? videoAnalysisId ?? '',
        comments = comments ?? comment ?? '';

  String get videoAnalysisId => videoId;
  String get comment => comments;
}
