import '../entities/ground_booking.dart';
import '../entities/slot_reservation.dart';
import '../entities/venue_cancellation_policy.dart';
import '../entities/venue_equipment.dart';

abstract class GroundBookingRepository {
  Future<SlotReservation> reserveSlot({
    required String userId,
    required String venueId,
    required String resourceId,
    required String date,
    required String startTime,
    required String endTime,
    List<Map<String, String>> dateSlots = const [],
  });

  Future<List<GroundBooking>> createBooking({
    required String reservationId,
    required String userId,
    required String venueId,
    required String venueName,
    required String resourceId,
    required String resourceName,
    required String sportId,
    required String sportName,
    required String date,
    required String startTime,
    required String endTime,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
    List<VenueEquipment> selectedEquipments = const [],
    List<String> selectedDates = const [],
    List<Map<String, String>> dateSlots = const [],
  });

  Future<List<GroundBooking>> getMyBookings(String userId);

  Future<GroundBooking?> getBookingById(String bookingId);

  Future<GroundBooking> cancelBooking({
    required String bookingId,
    required String reason,
  });

  Future<GroundBooking> rescheduleBooking({
    required String bookingId,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  });

  Future<VenueCancellationPolicy> getCancellationPolicy(String venueId);
}
