import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/booking_enums.dart';
import '../../domain/entities/payment_order.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/academy_booking_local_data_source.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final AcademyBookingLocalDataSource _localDataSource;

  PaymentRepositoryImpl(
      {required AcademyBookingLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Result<PaymentOrder>> createPaymentOrder({
    required String bookingId,
    required int amountInPaise,
    required String idempotencyKey,
  }) async {
    try {
      final existingOrders = await _localDataSource.getPaymentOrders();
      final duplicate = existingOrders.where(
          (o) => o.bookingId == bookingId && o.status == PaymentStatus.success);
      if (duplicate.isNotEmpty) {
        return Result.success(duplicate.first);
      }

      final order = PaymentOrder(
        id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'player_001',
        bookingId: bookingId,
        orderId: 'ord_${idempotencyKey.hashCode.abs()}',
        transactionId: 'txn_${DateTime.now().millisecondsSinceEpoch}',
        amountInPaise: amountInPaise,
        status: PaymentStatus.pending,
        gateway: 'RAZORPAY_MOCK',
        createdAt: DateTime.now(),
      );

      await _localDataSource.savePaymentOrder(order);
      return Result.success(order);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to create payment order: ${e.toString()}'));
    }
  }

  @override
  Future<Result<PaymentOrder>> verifyPayment({
    required String orderId,
    required String transactionId,
  }) async {
    try {
      final orders = await _localDataSource.getPaymentOrders();
      final order = orders.firstWhere(
        (o) => o.orderId == orderId || o.id == orderId,
        orElse: () => orders.first,
      );

      final verified = PaymentOrder(
        id: order.id,
        userId: order.userId,
        bookingId: order.bookingId,
        orderId: order.orderId,
        transactionId: transactionId,
        amountInPaise: order.amountInPaise,
        currency: order.currency,
        status: PaymentStatus.success,
        gateway: order.gateway,
        createdAt: order.createdAt,
      );

      await _localDataSource.savePaymentOrder(verified);
      return Result.success(verified);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to verify payment: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<PaymentOrder>>> getPaymentHistory() async {
    try {
      final list = await _localDataSource.getPaymentOrders();
      return Result.success(list);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch payment history: ${e.toString()}'));
    }
  }
}
