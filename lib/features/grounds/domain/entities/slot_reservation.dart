import 'ground_enums.dart';

class SlotReservation {
  final String id;
  final String userId;
  final String venueId;
  final String resourceId;
  final String date; // YYYY-MM-DD
  final String startTime;
  final String endTime;
  final DateTime expiresAt;
  final ReservationStatus status;
  final int? totalAmountPaise;

  const SlotReservation({
    required this.id,
    required this.userId,
    required this.venueId,
    required this.resourceId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.expiresAt,
    required this.status,
    this.totalAmountPaise,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
