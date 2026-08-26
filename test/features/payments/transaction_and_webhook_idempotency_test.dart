import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/payments/data/datasources/payment_local_data_source.dart';
import 'package:sports_platform/features/payments/domain/entities/payment_intent.dart';
import 'package:sports_platform/features/payments/domain/entities/payment_webhook_event.dart';

void main() {
  group('Transaction & Webhook Idempotency Tests', () {
    late PaymentLocalDataSource dataSource;

    setUp(() {
      dataSource = PaymentLocalDataSource();
    });

    test('verifyAndCompletePayment records financial transaction ledger entry',
        () async {
      final intent = await dataSource.createPaymentIntent(
        userId: 'usr_101',
        purpose: PaymentPurpose.marketplaceOrder,
        referenceType: 'marketplaceOrder',
        referenceId: 'ORD-999',
        amountRupees: 1200.0,
      );

      final txn = await dataSource.verifyAndCompletePayment(
        paymentIntentId: intent.id,
        providerTransactionId: 'pay_mock_txn_1',
      );

      expect(txn.status, equals(PaymentStatus.success));
      expect(txn.amountPaise, equals(120000));
      expect(txn.providerTransactionId, equals('pay_mock_txn_1'));
    });

    test(
        'processWebhookEvent enforces idempotency by ignoring duplicate event IDs',
        () async {
      final event = PaymentWebhookEvent(
        eventId: 'evt_dup_1001',
        provider: 'razorpay',
        eventType: 'payment.success',
        payload: const {'paymentIntentId': 'pi_101'},
        receivedAt: DateTime.now(),
      );

      final firstProcessed = await dataSource.processWebhookEvent(event);
      expect(firstProcessed, isTrue);

      final duplicateProcessed = await dataSource.processWebhookEvent(event);
      expect(duplicateProcessed, isFalse);
    });
  });
}
