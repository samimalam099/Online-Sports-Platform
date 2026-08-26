enum AvailabilityStatus {
  available,
  blocked,
  leave,
}

class CoachAvailability {
  final String coachId;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final AvailabilityStatus status;

  const CoachAvailability({
    required this.coachId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.status = AvailabilityStatus.available,
  });
}
