import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/payments/data/datasources/payment_local_data_source.dart';
import 'package:sports_platform/features/payments/domain/entities/fee_breakdown.dart';

void main() {
  group('Coupons & Partner Earnings Tests', () {
    late PaymentLocalDataSource dataSource;

    setUp(() {
      dataSource = PaymentLocalDataSource();
    });

    test(
        'validateCoupon checks minimum amount eligibility and calculates discount',
        () async {
      final validCoupon = await dataSource.validateCoupon('SPORTS10', 800.0);
      expect(validCoupon, isNotNull);
      expect(validCoupon!.calculateDiscount(800.0), equals(80.0));

      final ineligibleCoupon =
          await dataSource.validateCoupon('SPORTS10', 200.0);
      expect(ineligibleCoupon, isNull);
    });

    test(
        'FeeBreakdown calculates gross amount with platform fee (2%) and GST (18%)',
        () {
      final breakdown = FeeBreakdown.calculate(baseAmount: 1000.0);

      expect(breakdown.partnerAmount, equals(1000.0));
      expect(breakdown.platformFee, equals(20.0));
      expect(breakdown.tax, equals(183.6)); // (1000 + 20) * 18%
      expect(breakdown.grossAmount, equals(1203.6));
    });

    test('getPartnerEarnings returns verified partner earnings records',
        () async {
      final earnings = await dataSource.getPartnerEarnings('coach_1');

      expect(earnings.isNotEmpty, isTrue);
      final e = earnings.first;
      expect(e.partnerId, equals('coach_1'));
      expect(e.netAmount, equals(1470.0));
    });
  });
}
