class SportsNewsItem {
  final String id;
  final String title;
  final String summary;
  final String sportId;
  final String source;
  final DateTime publishedAt;
  final String? image;
  final String? url;

  const SportsNewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.sportId,
    required this.source,
    required this.publishedAt,
    this.image,
    this.url,
  });
}
