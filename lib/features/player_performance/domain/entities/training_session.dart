enum TrainingType {
  academy,
  coach,
  individual,
  tournamentPreparation,
}

class TrainingSession {
  final String id;
  final String playerId;
  final String? academyId;
  final String? coachId;
  final String sportId;
  final TrainingType type;
  final int durationMinutes;
  final String notes;
  final DateTime startedAt;
  final DateTime completedAt;

  const TrainingSession({
    required this.id,
    required this.playerId,
    this.academyId,
    this.coachId,
    required this.sportId,
    required this.type,
    required this.durationMinutes,
    required this.notes,
    required this.startedAt,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playerId': playerId,
      'academyId': academyId,
      'coachId': coachId,
      'sportId': sportId,
      'type': type.name,
      'durationMinutes': durationMinutes,
      'notes': notes,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory TrainingSession.fromJson(Map<String, dynamic> json) {
    return TrainingSession(
      id: json['id'] as String? ?? '',
      playerId: json['playerId'] as String? ?? '',
      academyId: json['academyId'] as String?,
      coachId: json['coachId'] as String?,
      sportId: json['sportId'] as String? ?? 'badminton',
      type: TrainingType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TrainingType.individual,
      ),
      durationMinutes: json['durationMinutes'] as int? ?? 60,
      notes: json['notes'] as String? ?? '',
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : DateTime.now(),
    );
  }
}
