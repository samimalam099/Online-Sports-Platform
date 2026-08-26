class SportsKnowledgeItem {
  final String id;
  final String title;
  final String sport;
  final String category; // rules, techniques, formats, general
  final String summary;
  final String content;

  const SportsKnowledgeItem({
    required this.id,
    required this.title,
    required this.sport,
    required this.category,
    required this.summary,
    required this.content,
  });
}
