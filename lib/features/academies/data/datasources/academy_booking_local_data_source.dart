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
  static final List<AcademyMembership> _memberships = [
    AcademyMembership(
      id: 'mem_demo_1',
      membershipNumber: 'SP-884920',
      userId: 'player_001',
      academyId: 'demo_academy_cricket_1',
      academyName: 'Demo Royal Cricket Academy',
      sportId: 'cricket',
      sportName: 'Cricket',
      planId: 'plan_cricket_1',
      planName: 'Monthly Membership',
      batchId: 'b1',
      batchName: 'Cricket Beginner Morning Batch',
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      endDate: DateTime.now().add(const Duration(days: 20)),
      status: MembershipStatus.active,
      approvalStatus: 'AUTO_APPROVED',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  static final List<AcademyBooking> _bookings = [
    AcademyBooking(
      id: 'bk_demo_1',
      userId: 'player_001',
      academyId: 'demo_academy_cricket_1',
      academyName: 'Demo Royal Cricket Academy',
      type: BookingType.membership,
      membershipId: 'mem_demo_1',
      sportName: 'Cricket',
      batchName: 'Cricket Beginner Morning Batch',
      status: BookingStatus.confirmed,
      paymentId: 'pay_demo_101',
      amountInPaise: 200000,
      platformFeeInPaise: 4000,
      taxInPaise: 36720,
      totalAmountInPaise: 240720,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  static final List<PaymentOrder> _payments = [
    PaymentOrder(
      id: 'pay_demo_101',
      userId: 'player_001',
      bookingId: 'bk_demo_1',
      orderId: 'ord_rzp_994810',
      transactionId: 'txn_rzp_883019',
      amountInPaise: 240720,
      currency: 'INR',
      status: PaymentStatus.success,
      gateway: 'RAZORPAY_MOCK',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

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
