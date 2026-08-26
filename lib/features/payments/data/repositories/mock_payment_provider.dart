import '../../domain/entities/payment_intent.dart';
import '../../domain/services/payment_provider.dart';

enum MockPaymentResultMode {
  success,
  failure,
  timeout,
  cancelled,
}

class MockPaymentProvider implements PaymentProvider {
  MockPaymentResultMode mode;

  MockPaymentProvider({this.mode = MockPaymentResultMode.success});

  @override
  Future<void> initialize() async {}

  @override
  Future<Map<String, dynamic>> createPayment({
    required PaymentIntent intent,
  }) async {
    return {
      'gatewayOrderId': 'order_mock_${intent.id}',
      'paymentIntentId': intent.id,
      'amountPaise': intent.amountPaise,
      'currency': intent.currency,
    };
  }

  @override
  Future<PaymentStatus> getPaymentStatus(String paymentIntentId) async {
    switch (mode) {
      case MockPaymentResultMode.success:
        return PaymentStatus.success;
      case MockPaymentResultMode.failure:
        return PaymentStatus.failed;
      case MockPaymentResultMode.timeout:
        return PaymentStatus.expired;
      case MockPaymentResultMode.cancelled:
        return PaymentStatus.cancelled;
    }
  }

  @override
  Future<bool> verifyPayment({
    required String paymentIntentId,
    required String providerTransactionId,
    required String signature,
  }) async {
    return mode == MockPaymentResultMode.success;
  }

  @override
  Future<bool> refundPayment({
    required String paymentIntentId,
    required double amount,
    required String reason,
  }) async {
    return true;
  }
}
