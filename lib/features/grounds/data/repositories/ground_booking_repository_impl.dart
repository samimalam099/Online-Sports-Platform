import '../../domain/entities/ground_booking.dart';
import '../../domain/entities/slot_reservation.dart';
import '../../domain/entities/venue_cancellation_policy.dart';
import '../../domain/entities/venue_equipment.dart';
import '../../domain/repositories/ground_booking_repository.dart';
import '../datasources/ground_local_data_source.dart';
import '../datasources/ground_remote_data_source.dart';

class GroundBookingRepositoryImpl implements GroundBookingRepository {
  final GroundRemoteDataSource? _remoteDataSource;
  final GroundLocalDataSource? _localDataSource;

  GroundBookingRepositoryImpl([dynamic dataSource])
      : _remoteDataSource = dataSource is GroundRemoteDataSource ? dataSource : null,
        _localDataSource = dataSource is GroundLocalDataSource ? dataSource : null;

  @override
  Future<SlotReservation> reserveSlot({
    required String userId,
    required String venueId,
    required String resourceId,
    required String date,
    required String startTime,
    required String endTime,
    List<Map<String, String>> dateSlots = const [],
  }) {
    if (_remoteDataSource != null) {
      return _remoteDataSource.reserveSlot(
        userId: userId,
        venueId: venueId,
        resourceId: resourceId,
        date: date,
        startTime: startTime,
        endTime: endTime,
        dateSlots: dateSlots,
      );
    }
    return _localDataSource!.reserveSlot(
      userId: userId,
      venueId: venueId,
      resourceId: resourceId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      dateSlots: dateSlots,
    );
  }

  @override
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
  }) {
    if (_remoteDataSource != null) {
      return _remoteDataSource.createBooking(
        reservationId: reservationId,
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
        paymentId: paymentId,
        amountInPaise: amountInPaise,
        platformFeeInPaise: platformFeeInPaise,
        taxInPaise: taxInPaise,
        totalAmountInPaise: totalAmountInPaise,
        selectedEquipments: selectedEquipments,
        selectedDates: selectedDates,
        dateSlots: dateSlots,
      );
    }
    return _localDataSource!.createBooking(
      reservationId: reservationId,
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
      paymentId: paymentId,
      amountInPaise: amountInPaise,
      platformFeeInPaise: platformFeeInPaise,
      taxInPaise: taxInPaise,
      totalAmountInPaise: totalAmountInPaise,
      selectedEquipments: selectedEquipments,
      selectedDates: selectedDates,
      dateSlots: dateSlots,
    );
  }

  @override
  Future<List<GroundBooking>> getMyBookings(String userId) {
    if (_remoteDataSource != null) return _remoteDataSource.getMyBookings(userId);
    return _localDataSource!.getMyBookings(userId);
  }

  @override
  Future<GroundBooking?> getBookingById(String bookingId) {
    if (_remoteDataSource != null) return _remoteDataSource.getBookingById(bookingId);
    return _localDataSource!.getBookingById(bookingId);
  }

  @override
  Future<GroundBooking> cancelBooking({
    required String bookingId,
    required String reason,
  }) {
    if (_remoteDataSource != null) {
      return _remoteDataSource.cancelBooking(bookingId: bookingId, reason: reason);
    }
    return _localDataSource!.cancelBooking(bookingId: bookingId, reason: reason);
  }

  @override
  Future<GroundBooking> rescheduleBooking({
    required String bookingId,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  }) {
    if (_remoteDataSource != null) {
      return _remoteDataSource.rescheduleBooking(
        bookingId: bookingId,
        newDate: newDate,
        newStartTime: newStartTime,
        newEndTime: newEndTime,
      );
    }
    return _localDataSource!.rescheduleBooking(
      bookingId: bookingId,
      newDate: newDate,
      newStartTime: newStartTime,
      newEndTime: newEndTime,
    );
  }

  @override
  Future<VenueCancellationPolicy> getCancellationPolicy(String venueId) {
    if (_remoteDataSource != null) return _remoteDataSource.getCancellationPolicy(venueId);
    return _localDataSource!.getCancellationPolicy(venueId);
  }
}
