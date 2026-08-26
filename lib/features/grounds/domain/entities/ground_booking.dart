import 'ground_enums.dart';
import 'venue_equipment.dart';

class GroundBooking {
  final String id;
  final String bookingNumber; // e.g. "GRD-948102"
  final String userId;
  final String venueId;
  final String venueName;
  final String resourceId;
  final String resourceName;
  final String sportId;
  final String sportName;
  final String date; // YYYY-MM-DD
  final String startTime;
  final String endTime;
  final GroundBookingStatus status;
  final String paymentId;
  final int amountInPaise;
  final int platformFeeInPaise;
  final int taxInPaise;
  final int totalAmountInPaise;
  final String currency;
  final List<VenueEquipment> selectedEquipments;
  final String qrCodeData;
  final DateTime createdAt;

  const GroundBooking({
    required this.id,
    required this.bookingNumber,
    required this.userId,
    required this.venueId,
    required this.venueName,
    required this.resourceId,
    required this.resourceName,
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
    required this.selectedEquipments,
    required this.qrCodeData,
    required this.createdAt,
  });

  GroundBooking copyWith({GroundBookingStatus? status}) {
    return GroundBooking(
      id: id,
      bookingNumber: bookingNumber,
      userId: userId,
      venueId: venueId,
      venueName: venueName,
      resourceId: resourceId,
      resourceName: resourceName,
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
      selectedEquipments: selectedEquipments,
      qrCodeData: qrCodeData,
      createdAt: createdAt,
    );
  }
}
