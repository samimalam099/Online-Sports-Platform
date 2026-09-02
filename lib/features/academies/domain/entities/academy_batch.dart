enum BatchStatus {
  active,
  full,
  inactive,
  cancelled,
}

class AcademyBatch {
  final String id;
  final String academyId;
  final String sportId;
  final String sportName;
  final String coachId;
  final String? coachName;
  final String name; // Cricket Beginner Morning Batch
  final String level; // Beginner, Intermediate, Advanced
  final String ageGroup; // Under 14, Open, Adults
  final List<String> daysOfWeek; // Mon, Wed, Fri
  final String startTime; // 06:00 AM
  final String endTime; // 07:30 AM
  final int capacity;
  final int currentEnrollment;
  final double price;
  final String pricePeriod; // month, session
  final BatchStatus status;

  const AcademyBatch({
    required this.id,
    required this.academyId,
    this.sportId = 'cricket',
    required this.sportName,
    this.coachId = 'coach_1',
    this.coachName,
    required this.name,
    required this.level,
    this.ageGroup = 'Under 16',
    required this.daysOfWeek,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    this.currentEnrollment = 0,
    required this.price,
    this.pricePeriod = 'month',
    this.status = BatchStatus.active,
  });

  List<String> get days => daysOfWeek;
  int get availableSeats => (capacity - currentEnrollment).clamp(0, capacity);
  bool get isActive => status == BatchStatus.active && availableSeats > 0;
  bool get isFull =>
      currentEnrollment >= capacity || status == BatchStatus.full;
}
