enum AvailabilityStatus {
  available,
  unavailable,
}

class CoachAvailability {
  final String id;
  final String coachId;
  final int dayOfWeek; // 1 = Mon, 7 = Sun
  final String startTime; // "07:00"
  final String endTime; // "19:00"
  final String timezone;
  final AvailabilityStatus status;

  const CoachAvailability({
    required this.id,
    required this.coachId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.timezone = 'Asia/Kolkata',
    this.status = AvailabilityStatus.available,
  });
}
