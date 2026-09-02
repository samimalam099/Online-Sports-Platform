enum RecommendationItemType {
  academy,
  coach,
  ground,
  tournament,
  match,
  product,
  content,
  video;

  String get displayName {
    switch (this) {
      case RecommendationItemType.academy:
        return 'Academy';
      case RecommendationItemType.coach:
        return 'Coach';
      case RecommendationItemType.ground:
        return 'Venue / Ground';
      case RecommendationItemType.tournament:
        return 'Tournament';
      case RecommendationItemType.match:
        return 'Live Match';
      case RecommendationItemType.product:
        return 'Sports Gear';
      case RecommendationItemType.content:
        return 'Sports Content';
      case RecommendationItemType.video:
        return 'Video Analysis';
    }
  }
}

class RecommendationScore {
  final String itemId;
  final RecommendationItemType itemType;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String sportId;
  final String sportName;
  final double relevanceScore; // 0.0 to 1.0
  final double interestScore; // 0.0 to 1.0
  final double distanceScore; // 0.0 to 1.0
  final double availabilityScore; // 0.0 to 1.0
  final double qualityScore; // 0.0 to 1.0
  final double skillMatchScore; // 0.0 to 1.0
  final double goalMatchScore; // 0.0 to 1.0
  final double finalScore; // 0.0 to 1.0
  final String explanation; // "Recommended because..."
  final String reasonCode;
  final Map<String, dynamic> attributes;

  const RecommendationScore({
    required this.itemId,
    required this.itemType,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    required this.sportId,
    required this.sportName,
    this.relevanceScore = 0.0,
    this.interestScore = 0.0,
    this.distanceScore = 0.0,
    this.availabilityScore = 1.0,
    this.qualityScore = 0.0,
    this.skillMatchScore = 0.0,
    this.goalMatchScore = 0.0,
    required this.finalScore,
    required this.explanation,
    required this.reasonCode,
    this.attributes = const {},
  });
}
