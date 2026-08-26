import '../entities/payment_intent.dart';

abstract class PaymentProvider {
  Future<void> initialize();

  Future<Map<String, dynamic>> createPayment({
    required PaymentIntent intent,
  });

  Future<PaymentStatus> getPaymentStatus(String paymentIntentId);

  Future<bool> verifyPayment({
    required String paymentIntentId,
    required String providerTransactionId,
    required String signature,
  });

  Future<bool> refundPayment({
    required String paymentIntentId,
    required double amount,
    required String reason,
  });
}
