import '../../../grounds/domain/entities/time_slot.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_slot_reservation.dart';
import '../../domain/repositories/coach_booking_repository.dart';
import '../datasources/coach_local_data_source.dart';

class CoachBookingRepositoryImpl implements CoachBookingRepository {
  final CoachLocalDataSource _dataSource;

  CoachBookingRepositoryImpl(this._dataSource);

  @override
  Future<List<TimeSlot>> getCoachAvailability({
    required String coachId,
    required String date,
    required CoachingType coachingType,
  }) async {
    return _dataSource.getCoachAvailability(coachId, date, coachingType);
  }

  @override
  Future<CoachSlotReservation> reserveCoachSlot({
    required String coachId,
    required String userId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    return _dataSource.reserveCoachSlot(
      coachId: coachId,
      userId: userId,
      date: date,
      startTime: startTime,
      endTime: endTime,
    );
  }

  @override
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
  }) async {
    final bookingNumber =
        'COACH-${(100000 + (DateTime.now().millisecondsSinceEpoch % 900000))}';
    final qrCodeData =
        '$bookingNumber|$coachId|$userId|${DateTime.now().toIso8601String()}';

    final booking = CoachBooking(
      id: 'c_bk_${DateTime.now().millisecondsSinceEpoch}',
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
      status: CoachBookingStatus.confirmed,
      paymentId: paymentId,
      amountInPaise: amountInPaise,
      platformFeeInPaise: platformFeeInPaise,
      taxInPaise: taxInPaise,
      totalAmountInPaise: totalAmountInPaise,
      currency: currency,
      locationNotes: locationNotes,
      qrCodeData: qrCodeData,
      createdAt: DateTime.now(),
    );

    return _dataSource.createCoachBooking(booking);
  }

  @override
  Future<List<CoachBooking>> getMyCoachBookings({String? userId}) async {
    return _dataSource.getMyCoachBookings(userId ?? 'current_user');
  }

  @override
  Future<CoachBooking?> getCoachBookingById(String bookingId) async {
    return _dataSource.getCoachBookingById(bookingId);
  }

  @override
  Future<bool> cancelCoachBooking({
    required String bookingId,
    required String reason,
  }) async {
    return _dataSource.cancelCoachBooking(bookingId);
  }
}
