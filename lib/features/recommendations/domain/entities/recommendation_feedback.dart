import 'recommendation_score.dart';

enum RecommendationFeedbackType {
  like,
  dislike,
  notInterested,
  showMore,
  showLess,
  dismissed;

  String get displayName {
    switch (this) {
      case RecommendationFeedbackType.like:
        return 'Like';
      case RecommendationFeedbackType.dislike:
        return 'Dislike';
      case RecommendationFeedbackType.notInterested:
        return 'Not Interested';
      case RecommendationFeedbackType.showMore:
        return 'Show More Like This';
      case RecommendationFeedbackType.showLess:
        return 'Show Less Like This';
      case RecommendationFeedbackType.dismissed:
        return 'Dismiss';
    }
  }
}

class RecommendationFeedback {
  final String id;
  final String userId;
  final String itemId;
  final RecommendationItemType itemType;
  final RecommendationFeedbackType feedbackType;
  final DateTime createdAt;

  const RecommendationFeedback({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.itemType,
    required this.feedbackType,
    required this.createdAt,
  });
}
