class CoachExperience {
  final String id;
  final String coachId;
  final String organization; // e.g. "Jaipur Cricket Academy"
  final String role; // e.g. "Head Batting Coach"
  final String startDate; // e.g. "2019"
  final String? endDate; // e.g. "Present" or "2023"
  final String description;

  const CoachExperience({
    required this.id,
    required this.coachId,
    required this.organization,
    required this.role,
    required this.startDate,
    this.endDate,
    required this.description,
  });
}
