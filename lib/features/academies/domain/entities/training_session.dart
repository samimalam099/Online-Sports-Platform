enum SessionStatus {
  scheduled,
  ongoing,
  completed,
  cancelled,
}

enum SessionBookingStatus {
  booked,
  attended,
  cancelled,
  absent,
}

class TrainingSession {
  final String id;
  final String academyId;
  final String batchId;
  final String coachId;
  final String venueId;
  final DateTime startTime;
  final DateTime endTime;
  final SessionStatus status;
  final int capacity;
  final int currentEnrolled;

  const TrainingSession({
    required this.id,
    required this.academyId,
    required this.batchId,
    required this.coachId,
    required this.venueId,
    required this.startTime,
    required this.endTime,
    this.status = SessionStatus.scheduled,
    required this.capacity,
    this.currentEnrolled = 0,
  });

  bool get isFull => currentEnrolled >= capacity;
}

class TrainingSessionBooking {
  final String id;
  final String sessionId;
  final String playerId;
  final String membershipId;
  final SessionBookingStatus status;
  final DateTime createdAt;

  const TrainingSessionBooking({
    required this.id,
    required this.sessionId,
    required this.playerId,
    required this.membershipId,
    this.status = SessionBookingStatus.booked,
    required this.createdAt,
  });
}
