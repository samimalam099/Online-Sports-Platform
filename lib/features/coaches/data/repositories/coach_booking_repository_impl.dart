import '../../../grounds/domain/entities/time_slot.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_slot_reservation.dart';
import '../../domain/repositories/coach_booking_repository.dart';
import '../datasources/coach_local_data_source.dart';
import '../datasources/coach_remote_data_source.dart';

class CoachBookingRepositoryImpl implements CoachBookingRepository {
  final CoachRemoteDataSource? _remoteDataSource;
  final CoachLocalDataSource? _localDataSource;

  CoachBookingRepositoryImpl([dynamic dataSource, CoachLocalDataSource? localDataSource])
      : _remoteDataSource = dataSource is CoachRemoteDataSource ? dataSource : null,
        _localDataSource = dataSource is CoachLocalDataSource
            ? dataSource
            : (localDataSource ?? CoachLocalDataSource());

  @override
  Future<List<TimeSlot>> getCoachAvailability({
    required String coachId,
    required String date,
    required CoachingType coachingType,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        final slots = await remote.getAvailability(coachId: coachId, date: date);
        if (slots.isNotEmpty) return slots;
      } catch (_) {}
    }
    return _localDataSource!.getCoachAvailability(coachId, date, coachingType);
  }

  @override
  Future<CoachSlotReservation> reserveCoachSlot({
    required String coachId,
    required String userId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        return await remote.reserveSlot(
          userId: userId,
          coachId: coachId,
          date: date,
          startTime: startTime,
          endTime: endTime,
        );
      } catch (_) {}
    }
    return _localDataSource!.reserveCoachSlot(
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
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        return await remote.createBooking(
          reservationId: reservationId,
          userId: userId,
          coachId: coachId,
          coachName: coachName,
          planId: pricingPlanId,
          planName: 'Standard Plan',
          date: date,
          startTime: startTime,
          endTime: endTime,
          paymentId: paymentId,
          amountInPaise: amountInPaise,
          platformFeeInPaise: platformFeeInPaise,
          taxInPaise: taxInPaise,
          totalAmountInPaise: totalAmountInPaise,
          coachingType: coachingType,
          locationAddress: locationNotes ?? 'Sports Complex',
        );
      } catch (_) {}
    }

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

    return _localDataSource!.createCoachBooking(booking);
  }

  @override
  Future<List<CoachBooking>> getMyCoachBookings({String? userId}) async {
    final remote = _remoteDataSource;
    if (remote != null && userId != null && userId.isNotEmpty) {
      try {
        return await remote.getMyBookings(userId);
      } catch (_) {}
    }
    return _localDataSource!.getMyCoachBookings(userId ?? 'current_user');
  }

  @override
  Future<CoachBooking?> getCoachBookingById(String bookingId) async {
    return _localDataSource!.getCoachBookingById(bookingId);
  }

  @override
  Future<bool> cancelCoachBooking({
    required String bookingId,
    required String reason,
  }) async {
    final remote = _remoteDataSource;
    if (remote != null) {
      try {
        await remote.cancelBooking(bookingId: bookingId, reason: reason);
        return true;
      } catch (_) {}
    }
    return _localDataSource!.cancelCoachBooking(bookingId);
  }
}

