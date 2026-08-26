import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/utils/admission_price_calculator.dart';

void main() {
  group('AdmissionPriceCalculator Tests', () {
    test('converts INR Rupees to Paise and vice versa accurately', () {
      expect(AdmissionPriceCalculator.rupeesToPaise(2000.0), equals(200000));
      expect(AdmissionPriceCalculator.paiseToRupees(200000), equals(2000.0));
      expect(AdmissionPriceCalculator.paiseToRupees(240720), equals(2407.20));
    });

    test('formatPaiseToRupees formats INR currency strings correctly', () {
      expect(AdmissionPriceCalculator.formatPaiseToRupees(200000),
          equals('₹2000'));
      expect(AdmissionPriceCalculator.formatPaiseToRupees(240720),
          equals('₹2407.20'));
    });

    test(
        'calculateBreakdown computes base, platform fee (2%), GST (18%), and total in paise',
        () {
      final breakdown = AdmissionPriceCalculator.calculateBreakdown(
        basePriceInRupees: 2000.0,
      );

      expect(breakdown['basePaise'], equals(200000));
      expect(
          breakdown['platformFeePaise'], equals(4000)); // 2% of 200,000 = 4,000
      expect(breakdown['taxPaise'], equals(36720)); // 18% of 204,000 = 36,720
      expect(
          breakdown['totalPaise'], equals(240720)); // 200,000 + 4,000 + 36,720
    });
  });
}
