import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/ai_assistant/domain/services/sports_recommendation_engine.dart';

void main() {
  group('SportsRecommendationEngine Explainable Recommendation Tests', () {
    late SportsRecommendationEngine engine;

    setUp(() {
      engine = SportsRecommendationEngine();
    });

    test('getRecommendations returns items with clear rationale explanations',
        () async {
      final recs = await engine.getRecommendations(
        userId: 'usr_101',
        sport: 'Badminton',
        location: 'Jaipur',
        maxBudget: 500.0,
      );

      expect(recs.isNotEmpty, isTrue);
      expect(recs.first.explanation.contains('Recommended because'), isTrue);
      expect(recs.first.rating, equals(4.9));
    });
  });
}
