import '../entities/ai_message.dart';

abstract class RecommendationRepository {
  Future<List<AiSearchResult>> getRecommendations({
    required String query,
    String? sport,
    String? location,
    double? maxPrice,
    double? maxDistanceKm,
    int limit = 5,
  });
}
