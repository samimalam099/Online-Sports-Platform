enum BatchStatus {
  active,
  full,
  paused,
  completed,
}

class Batch {
  final String id;
  final String academyId;
  final String sportId;
  final String name;
  final List<String> coachIds;
  final int capacity;
  final int currentEnrollment;
  final String schedule; // e.g. "Mon, Wed, Fri 07:00-08:30 AM"
  final double priceInRupees;
  final BatchStatus status;

  const Batch({
    required this.id,
    required this.academyId,
    required this.sportId,
    required this.name,
    this.coachIds = const [],
    required this.capacity,
    this.currentEnrollment = 0,
    required this.schedule,
    required this.priceInRupees,
    this.status = BatchStatus.active,
  });

  bool get isFull => currentEnrollment >= capacity;

  Batch copyWith({
    String? id,
    String? academyId,
    String? sportId,
    String? name,
    List<String>? coachIds,
    int? capacity,
    int? currentEnrollment,
    String? schedule,
    double? priceInRupees,
    BatchStatus? status,
  }) {
    return Batch(
      id: id ?? this.id,
      academyId: academyId ?? this.academyId,
      sportId: sportId ?? this.sportId,
      name: name ?? this.name,
      coachIds: coachIds ?? this.coachIds,
      capacity: capacity ?? this.capacity,
      currentEnrollment: currentEnrollment ?? this.currentEnrollment,
      schedule: schedule ?? this.schedule,
      priceInRupees: priceInRupees ?? this.priceInRupees,
      status: status ?? this.status,
    );
  }
}
