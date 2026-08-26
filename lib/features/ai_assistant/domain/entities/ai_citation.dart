class AiCitation {
  final String title;
  final String source;
  final String? url;
  final String? type;

  const AiCitation({
    required this.title,
    required this.source,
    this.url,
    this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'source': source,
      'url': url,
      'type': type,
    };
  }

  factory AiCitation.fromJson(Map<String, dynamic> json) {
    return AiCitation(
      title: json['title'] as String? ?? 'Sports Platform Reference',
      source: json['source'] as String? ?? 'Sports Platform Data',
      url: json['url'] as String?,
      type: json['type'] as String?,
    );
  }
}
