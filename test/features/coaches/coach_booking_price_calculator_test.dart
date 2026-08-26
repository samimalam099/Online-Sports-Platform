import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/utils/coach_booking_price_calculator.dart';

void main() {
  group('CoachBookingPriceCalculator Tests', () {
    test(
        'calculateBreakdown computes base, platform fee (2%), GST (18%) and total',
        () {
      final breakdown = CoachBookingPriceCalculator.calculateBreakdown(
        basePriceInPaise: 80000, // ₹800
      );

      expect(breakdown.basePriceInPaise, equals(80000));
      expect(breakdown.platformFeeInPaise,
          equals(1600)); // 2% of 80000 = 1600 (₹16)
      expect(breakdown.taxInPaise,
          equals(14688)); // 18% of (80000+1600) = 14688 (₹146.88)
      expect(breakdown.totalInPaise, equals(96288)); // ₹962.88

      expect(breakdown.basePriceRupees, equals('₹800'));
      expect(breakdown.platformFeeRupees, equals('₹16'));
      expect(breakdown.taxRupees, equals('₹146.88'));
      expect(breakdown.totalRupees, equals('₹962.88'));
    });

    test('formatPaiseToRupees formats zero decimals for whole rupees', () {
      expect(CoachBookingPriceCalculator.formatPaiseToRupees(50000),
          equals('₹500'));
      expect(CoachBookingPriceCalculator.formatPaiseToRupees(120000),
          equals('₹1200'));
    });
  });
}
