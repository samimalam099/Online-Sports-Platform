class AcademyCoachAssignment {
  final String id;
  final String academyId;
  final String coachId;
  final String role; // e.g. "Head Coach", "Assistant Coach"
  final String sportId;
  final DateTime assignedAt;
  final String status;

  const AcademyCoachAssignment({
    required this.id,
    required this.academyId,
    required this.coachId,
    required this.role,
    required this.sportId,
    required this.assignedAt,
    this.status = 'active',
  });
}
