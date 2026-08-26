class CoachSessionNote {
  final String id;
  final String coachId;
  final String playerId;
  final String bookingId;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CoachSessionNote({
    required this.id,
    required this.coachId,
    required this.playerId,
    required this.bookingId,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
}
