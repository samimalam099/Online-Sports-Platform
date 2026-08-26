class MarketplaceSeller {
  final String id;
  final String name;
  final String logo;
  final String description;
  final bool isVerified;
  final double rating;
  final int reviewCount;
  final DateTime createdAt;

  const MarketplaceSeller({
    required this.id,
    required this.name,
    required this.logo,
    required this.description,
    required this.isVerified,
    required this.rating,
    required this.reviewCount,
    required this.createdAt,
  });
}
