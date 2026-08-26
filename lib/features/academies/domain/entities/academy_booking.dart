import 'booking_enums.dart';

class AcademyBooking {
  final String id;
  final String userId;
  final String academyId;
  final String academyName;
  final BookingType type;
  final String? membershipId;
  final String? sessionId;
  final String sportName;
  final String batchName;
  final BookingStatus status;
  final String? paymentId;
  final int amountInPaise;
  final int platformFeeInPaise;
  final int taxInPaise;
  final int totalAmountInPaise;
  final DateTime createdAt;

  const AcademyBooking({
    required this.id,
    required this.userId,
    required this.academyId,
    required this.academyName,
    required this.type,
    this.membershipId,
    this.sessionId,
    required this.sportName,
    required this.batchName,
    required this.status,
    this.paymentId,
    required this.amountInPaise,
    required this.platformFeeInPaise,
    required this.taxInPaise,
    required this.totalAmountInPaise,
    required this.createdAt,
  });
}
