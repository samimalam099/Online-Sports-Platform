import '../entities/recommendation_feedback.dart';
import '../entities/recommendation_score.dart';

abstract class RecommendationEngine {
  /// Fetches a hybrid personalized feed of recommendations across all item types.
  Future<List<RecommendationScore>> getPersonalizedHome(String userId);

  /// Category-specific recommendation methods
  Future<List<RecommendationScore>> getRecommendedAcademies(String userId);
  Future<List<RecommendationScore>> getRecommendedGrounds(String userId);
  Future<List<RecommendationScore>> getRecommendedCoaches(String userId);
  Future<List<RecommendationScore>> getRecommendedTournaments(String userId);
  Future<List<RecommendationScore>> getRecommendedMatches(String userId);
  Future<List<RecommendationScore>> getRecommendedProducts(String userId);
  Future<List<RecommendationScore>> getRecommendedContent(String userId);

  /// Feedback Loop
  Future<void> submitFeedback(RecommendationFeedback feedback);
  Future<void> hideRecommendation(String userId, String itemId);

  /// Explainability
  Future<String> getWhyThisRecommendation(String userId, String itemId);
}
