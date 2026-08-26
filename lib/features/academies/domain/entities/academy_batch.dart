class AcademyBatch {
  final String id;
  final String academyId;
  final String sportName;
  final String name; // Cricket Beginner Morning Batch
  final String level; // Beginner, Intermediate, Advanced
  final List<String> days; // Mon, Wed, Fri
  final String startTime; // 6:00 AM
  final String endTime; // 7:30 AM
  final int capacity;
  final int availableSeats;
  final double price;
  final String pricePeriod; // month, session
  final String? coachName;
  final bool isActive;

  const AcademyBatch({
    required this.id,
    required this.academyId,
    required this.sportName,
    required this.name,
    required this.level,
    required this.days,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.availableSeats,
    required this.price,
    this.pricePeriod = 'month',
    this.coachName,
    this.isActive = true,
  });
}
