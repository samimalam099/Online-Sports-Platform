class AcademyAnnouncement {
  final String id;
  final String academyId;
  final String title;
  final String content;
  final String createdBy;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const AcademyAnnouncement({
    required this.id,
    required this.academyId,
    required this.title,
    required this.content,
    required this.createdBy,
    required this.createdAt,
    this.expiresAt,
  });
}
