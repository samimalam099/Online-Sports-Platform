import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/payments/data/datasources/payment_local_data_source.dart';
import 'package:sports_platform/features/payments/data/repositories/mock_payment_provider.dart';
import 'package:sports_platform/features/payments/domain/entities/money.dart';
import 'package:sports_platform/features/payments/domain/entities/payment_intent.dart';

void main() {
  group('PaymentIntent, Money & PaymentProvider Tests', () {
    late PaymentLocalDataSource dataSource;
    late MockPaymentProvider mockProvider;

    setUp(() {
      dataSource = PaymentLocalDataSource();
      mockProvider = MockPaymentProvider();
    });

    test(
        'Money object calculates paise correctly without floating-point errors',
        () {
      final m1 = Money.fromRupees(499.0);
      expect(m1.amountMinor, equals(49900));
      expect(m1.formatted, equals('₹499'));

      final m2 = Money.fromRupees(12.50);
      expect(m2.amountMinor, equals(1250));
      expect(m2.formatted, equals('₹12.50'));
    });

    test(
        'createPaymentIntent generates intent with amountPaise and pending status',
        () async {
      final intent = await dataSource.createPaymentIntent(
        userId: 'usr_101',
        purpose: PaymentPurpose.groundBooking,
        referenceType: 'groundBooking',
        referenceId: 'GRD-999',
        amountRupees: 800.0,
      );

      expect(intent.id, contains('pi_'));
      expect(intent.amountPaise, equals(80000));
      expect(intent.status, equals(PaymentStatus.pending));
    });

    test(
        'MockPaymentProvider returns deterministic success and verifies signature',
        () async {
      final intent = await dataSource.createPaymentIntent(
        userId: 'usr_101',
        purpose: PaymentPurpose.coachBooking,
        referenceType: 'coachBooking',
        referenceId: 'COACH-999',
        amountRupees: 1500.0,
      );

      final payload = await mockProvider.createPayment(intent: intent);
      expect(payload['gatewayOrderId'], contains('order_mock_'));

      final verified = await mockProvider.verifyPayment(
        paymentIntentId: intent.id,
        providerTransactionId: 'pay_mock_123',
        signature: 'sig_valid_abc',
      );
      expect(verified, isTrue);
    });
  });
}
