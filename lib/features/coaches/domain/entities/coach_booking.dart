import 'coach_enums.dart';

class CoachBooking {
  final String id;
  final String bookingNumber; // e.g. "COACH-982104"
  final String userId;
  final String coachId;
  final String coachName;
  final String pricingPlanId;
  final CoachingType coachingType;
  final String sportId;
  final String sportName;
  final String date; // YYYY-MM-DD
  final String startTime;
  final String endTime;
  final CoachBookingStatus status;
  final String paymentId;
  final int amountInPaise;
  final int platformFeeInPaise;
  final int taxInPaise;
  final int totalAmountInPaise;
  final String currency;
  final String? locationNotes;
  final String qrCodeData;
  final DateTime createdAt;

  const CoachBooking({
    required this.id,
    required this.bookingNumber,
    required this.userId,
    required this.coachId,
    required this.coachName,
    required this.pricingPlanId,
    required this.coachingType,
    required this.sportId,
    required this.sportName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.paymentId,
    required this.amountInPaise,
    required this.platformFeeInPaise,
    required this.taxInPaise,
    required this.totalAmountInPaise,
    required this.currency,
    this.locationNotes,
    required this.qrCodeData,
    required this.createdAt,
  });

  CoachBooking copyWith({CoachBookingStatus? status}) {
    return CoachBooking(
      id: id,
      bookingNumber: bookingNumber,
      userId: userId,
      coachId: coachId,
      coachName: coachName,
      pricingPlanId: pricingPlanId,
      coachingType: coachingType,
      sportId: sportId,
      sportName: sportName,
      date: date,
      startTime: startTime,
      endTime: endTime,
      status: status ?? this.status,
      paymentId: paymentId,
      amountInPaise: amountInPaise,
      platformFeeInPaise: platformFeeInPaise,
      taxInPaise: taxInPaise,
      totalAmountInPaise: totalAmountInPaise,
      currency: currency,
      locationNotes: locationNotes,
      qrCodeData: qrCodeData,
      createdAt: createdAt,
    );
  }
}
