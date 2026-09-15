import '../../domain/entities/academy_booking.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/booking_enums.dart';
import '../../domain/entities/payment_order.dart';

abstract class AcademyBookingLocalDataSource {
  Future<List<AcademyMembership>> getMemberships();
  Future<void> saveMembership(AcademyMembership membership);

  Future<List<AcademyBooking>> getBookings();
  Future<void> saveBooking(AcademyBooking booking);
  Future<bool> updateBookingStatus(String bookingId, BookingStatus status);

  Future<List<PaymentOrder>> getPaymentOrders();
  Future<void> savePaymentOrder(PaymentOrder order);
}

class AcademyBookingLocalDataSourceImpl
    implements AcademyBookingLocalDataSource {
  static final List<AcademyMembership> _memberships = [];
  static final List<AcademyBooking> _bookings = [];
  static final List<PaymentOrder> _payments = [];

  @override
  Future<List<AcademyMembership>> getMemberships() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _memberships;
  }

  @override
  Future<void> saveMembership(AcademyMembership membership) async {
    _memberships.insert(0, membership);
  }

  @override
  Future<List<AcademyBooking>> getBookings() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _bookings;
  }

  @override
  Future<void> saveBooking(AcademyBooking booking) async {
    _bookings.insert(0, booking);
  }

  @override
  Future<bool> updateBookingStatus(
      String bookingId, BookingStatus status) async {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final old = _bookings[idx];
      _bookings[idx] = AcademyBooking(
        id: old.id,
        userId: old.userId,
        academyId: old.academyId,
        academyName: old.academyName,
        type: old.type,
        membershipId: old.membershipId,
        sessionId: old.sessionId,
        sportName: old.sportName,
        batchName: old.batchName,
        status: status,
        paymentId: old.paymentId,
        amountInPaise: old.amountInPaise,
        platformFeeInPaise: old.platformFeeInPaise,
        taxInPaise: old.taxInPaise,
        totalAmountInPaise: old.totalAmountInPaise,
        createdAt: old.createdAt,
      );
      return true;
    }
    return false;
  }

  @override
  Future<List<PaymentOrder>> getPaymentOrders() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _payments;
  }

  @override
  Future<void> savePaymentOrder(PaymentOrder order) async {
    _payments.insert(0, order);
  }
}
