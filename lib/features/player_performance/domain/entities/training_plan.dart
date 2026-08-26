enum PlanStatus {
  draft,
  active,
  completed,
  paused,
}

class TrainingPlan {
  final String id;
  final String playerId;
  final String? coachId;
  final String sportId;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final PlanStatus status;

  const TrainingPlan({
    required this.id,
    required this.playerId,
    this.coachId,
    required this.sportId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.status = PlanStatus.active,
  });
}
