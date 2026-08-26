class SportsFeedItem {
  final String id;
  final String
      type; // match, tournament, academy, coach, venue, announcement, sportsNews
  final String sportId;
  final String title;
  final String description;
  final String? image;
  final String entityId;
  final String entityType;
  final String? location;
  final int priority;
  final DateTime publishedAt;
  final String? deepLink;

  const SportsFeedItem({
    required this.id,
    required this.type,
    required this.sportId,
    required this.title,
    required this.description,
    this.image,
    required this.entityId,
    required this.entityType,
    this.location,
    this.priority = 0,
    required this.publishedAt,
    this.deepLink,
  });
}
