import '../../domain/entities/ground_booking.dart';
import '../../domain/entities/slot_reservation.dart';
import '../../domain/entities/venue_cancellation_policy.dart';
import '../../domain/entities/venue_equipment.dart';
import '../../domain/repositories/ground_booking_repository.dart';
import '../datasources/ground_local_data_source.dart';

class GroundBookingRepositoryImpl implements GroundBookingRepository {
  final GroundLocalDataSource _dataSource;

  GroundBookingRepositoryImpl(this._dataSource);

  @override
  Future<SlotReservation> reserveSlot({
    required String userId,
    required String venueId,
    required String resourceId,
    required String date,
    required String startTime,
    required String endTime,
  }) {
    return _dataSource.reserveSlot(
      userId: userId,
      venueId: venueId,
      resourceId: resourceId,
      date: date,
      startTime: startTime,
      endTime: endTime,
    );
  }

  @override
  Future<GroundBooking> createBooking({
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
  }) {
    return _dataSource.createBooking(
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
    );
  }

  @override
  Future<List<GroundBooking>> getMyBookings(String userId) {
    return _dataSource.getMyBookings(userId);
  }

  @override
  Future<GroundBooking?> getBookingById(String bookingId) {
    return _dataSource.getBookingById(bookingId);
  }

  @override
  Future<GroundBooking> cancelBooking({
    required String bookingId,
    required String reason,
  }) {
    return _dataSource.cancelBooking(bookingId: bookingId, reason: reason);
  }

  @override
  Future<GroundBooking> rescheduleBooking({
    required String bookingId,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  }) {
    return _dataSource.rescheduleBooking(
      bookingId: bookingId,
      newDate: newDate,
      newStartTime: newStartTime,
      newEndTime: newEndTime,
    );
  }

  @override
  Future<VenueCancellationPolicy> getCancellationPolicy(String venueId) {
    return _dataSource.getCancellationPolicy(venueId);
  }
}
