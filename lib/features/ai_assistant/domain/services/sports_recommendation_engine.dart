class SportsRecommendationItem {
  final String id;
  final String title;
  final String subtitle;
  final String type; // academy, venue, coach, tournament, product
  final double rating;
  final String explanation;

  const SportsRecommendationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.rating,
    required this.explanation,
  });
}

class SportsRecommendationEngine {
  Future<List<SportsRecommendationItem>> getRecommendations({
    required String userId,
    required String sport,
    String? location,
    double? maxBudget,
  }) async {
    return [
      SportsRecommendationItem(
        id: 'rec_101',
        title: 'Apex Sports Academy',
        subtitle: 'Jaipur • 4.9 ★',
        type: 'academy',
        rating: 4.9,
        explanation:
            'Recommended because it is within your selected location ($location) and offers certified $sport coaching.',
      ),
      SportsRecommendationItem(
        id: 'rec_102',
        title: 'Sawai Mansingh Floodlit Arena',
        subtitle: 'Jaipur • ₹450/hr',
        type: 'venue',
        rating: 4.8,
        explanation:
            'Recommended because it matches your preferred sport ($sport) and fits under your target budget (₹$maxBudget).',
      ),
    ];
  }
}
