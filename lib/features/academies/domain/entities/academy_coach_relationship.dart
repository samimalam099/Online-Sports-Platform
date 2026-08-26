enum AcademyCoachRole {
  headCoach,
  assistantCoach,
  trainer,
  guestCoach,
}

enum RelationshipStatus {
  active,
  inactive,
  pending,
}

class AcademyCoachRelationship {
  final String id;
  final String academyId;
  final String coachId;
  final AcademyCoachRole role;
  final RelationshipStatus status;
  final DateTime startDate;
  final DateTime? endDate;

  const AcademyCoachRelationship({
    required this.id,
    required this.academyId,
    required this.coachId,
    required this.role,
    this.status = RelationshipStatus.active,
    required this.startDate,
    this.endDate,
  });
}
