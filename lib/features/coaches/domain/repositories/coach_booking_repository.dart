import '../../../grounds/domain/entities/time_slot.dart';
import '../entities/coach_booking.dart';
import '../entities/coach_enums.dart';
import '../entities/coach_slot_reservation.dart';

abstract class CoachBookingRepository {
  Future<List<TimeSlot>> getCoachAvailability({
    required String coachId,
    required String date,
    required CoachingType coachingType,
  });

  Future<CoachSlotReservation> reserveCoachSlot({
    required String coachId,
    required String userId,
    required String date,
    required String startTime,
    required String endTime,
  });

  Future<CoachBooking> createCoachBooking({
    required String reservationId,
    required String userId,
    required String coachId,
    required String coachName,
    required String pricingPlanId,
    required CoachingType coachingType,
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
    String currency = 'INR',
    String? locationNotes,
  });

  Future<List<CoachBooking>> getMyCoachBookings({String? userId});

  Future<CoachBooking?> getCoachBookingById(String bookingId);

  Future<bool> cancelCoachBooking({
    required String bookingId,
    required String reason,
  });
}
