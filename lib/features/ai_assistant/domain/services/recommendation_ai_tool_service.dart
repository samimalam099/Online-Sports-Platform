import '../../../recommendations/domain/services/recommendation_engine.dart';
import '../../../recommendations/data/repositories/sports_profile_repository_impl.dart';

class RecommendationAiToolService {
  final RecommendationEngine recommendationEngine;
  final SportsProfileRepository sportsProfileRepository;

  RecommendationAiToolService({
    required this.recommendationEngine,
    required this.sportsProfileRepository,
  });

  /// Handles user natural language query for AI recommendation assistant
  Future<String> handleAiQuery({
    required String userId,
    required String prompt,
  }) async {
    final lower = prompt.toLowerCase();

    if (lower.contains('recommend') ||
        lower.contains('suggest') ||
        lower.contains('for me')) {
      final recs = await recommendationEngine.getPersonalizedHome(userId);
      if (recs.isEmpty) {
        return 'I currently don\'t have enough activity history, but I recommend setting up your Sports Profile to receive tailored suggestions!';
      }
      final top3 = recs
          .take(3)
          .map((r) =>
              '• ${r.title} (${r.itemType.displayName}) - ${r.explanation}')
          .join('\n');
      return 'Here are top recommendations tailored for you:\n$top3';
    } else if (lower.contains('why') &&
        (lower.contains('showing') || lower.contains('see'))) {
      final recs = await recommendationEngine.getPersonalizedHome(userId);
      if (recs.isNotEmpty) {
        return 'You are seeing "${recs.first.title}" because: ${recs.first.explanation}';
      }
      return 'Recommendations are based on your primary sport, skill level, distance, and activity history.';
    } else if (lower.contains('make') && lower.contains('primary sport')) {
      final profile = await sportsProfileRepository.getProfile(userId);
      String newPrimary = 'Cricket';
      if (lower.contains('football')) newPrimary = 'Football';
      if (lower.contains('tennis')) newPrimary = 'Tennis';
      if (lower.contains('badminton')) newPrimary = 'Badminton';

      final updatedPrimary = [
        newPrimary,
        ...profile.primarySports.where((s) => s != newPrimary)
      ];
      final updated = profile.copyWith(primarySports: updatedPrimary);
      await sportsProfileRepository.updateProfile(updated);

      return 'Updated! $newPrimary is now set as your primary sport. Your home feed recommendations have been refreshed.';
    } else {
      return 'I can help you explore personalized recommendations, adjust your sports preferences, or explain why specific items are recommended!';
    }
  }
}
