import '../../../../core/utils/result.dart';
import '../entities/payment_order.dart';

abstract class PaymentRepository {
  Future<Result<PaymentOrder>> createPaymentOrder({
    required String bookingId,
    required int amountInPaise,
    required String idempotencyKey,
  });

  Future<Result<PaymentOrder>> verifyPayment({
    required String orderId,
    required String transactionId,
  });

  Future<Result<List<PaymentOrder>>> getPaymentHistory();
}
