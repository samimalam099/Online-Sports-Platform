import '../../../grounds/domain/entities/ground_enums.dart';

class CoachSlotReservation {
  final String id;
  final String userId;
  final String coachId;
  final String date; // YYYY-MM-DD
  final String startTime;
  final String endTime;
  final DateTime expiresAt;
  final ReservationStatus status;

  const CoachSlotReservation({
    required this.id,
    required this.userId,
    required this.coachId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.expiresAt,
    required this.status,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
