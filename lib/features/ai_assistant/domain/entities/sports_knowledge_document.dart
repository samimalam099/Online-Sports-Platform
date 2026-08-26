class SportsKnowledgeDocument {
  final String id;
  final String title;
  final String sport;
  final String content;
  final String source;
  final DateTime updatedAt;
  final Map<String, dynamic> metadata;

  const SportsKnowledgeDocument({
    required this.id,
    required this.title,
    required this.sport,
    required this.content,
    required this.source,
    required this.updatedAt,
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'sport': sport,
      'content': content,
      'source': source,
      'updatedAt': updatedAt.toIso8601String(),
      'metadata': metadata,
    };
  }

  factory SportsKnowledgeDocument.fromJson(Map<String, dynamic> json) {
    return SportsKnowledgeDocument(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Sports Knowledge',
      sport: json['sport'] as String? ?? 'general',
      content: json['content'] as String? ?? '',
      source: json['source'] as String? ?? 'Sports Rules KB',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? {},
    );
  }
}
