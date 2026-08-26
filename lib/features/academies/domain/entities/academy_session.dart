class AcademySession {
  final String id;
  final String academyId;
  final String academyName;
  final String sportName;
  final String batchName;
  final String? coachName;
  final DateTime date;
  final String startTime;
  final String endTime;
  final int capacity;
  final int availableSeats;
  final int priceInPaise;
  final String status; // scheduled, full, cancelled, completed

  const AcademySession({
    required this.id,
    required this.academyId,
    required this.academyName,
    required this.sportName,
    required this.batchName,
    this.coachName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.availableSeats,
    required this.priceInPaise,
    this.status = 'scheduled',
  });
}
