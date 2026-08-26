import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/utils/tournament_registration_price_calculator.dart';

void main() {
  group('TournamentRegistrationPriceCalculator Tests', () {
    test(
        'calculateBreakdown computes base, platform fee (2%), GST (18%), and total',
        () {
      const baseFeeInPaise = 150000; // ₹1,500
      final breakdown =
          TournamentRegistrationPriceCalculator.calculateBreakdown(
        baseEntryFeeInPaise: baseFeeInPaise,
      );

      expect(breakdown.baseEntryFeeInPaise, equals(150000));
      expect(breakdown.platformFeeInPaise, equals(3000)); // ₹30
      expect(breakdown.taxInPaise, equals(27540)); // ₹275.40
      expect(breakdown.totalInPaise, equals(180540)); // ₹1,805.40

      expect(breakdown.baseEntryFeeRupees, equals('₹1500'));
      expect(breakdown.platformFeeRupees, equals('₹30'));
      expect(breakdown.taxRupees, equals('₹275.40'));
      expect(breakdown.totalRupees, equals('₹1805.40'));
    });

    test('formatPaiseToRupees formats zero decimals for whole rupees', () {
      expect(TournamentRegistrationPriceCalculator.formatPaiseToRupees(50000),
          equals('₹500'));
      expect(TournamentRegistrationPriceCalculator.formatPaiseToRupees(1250),
          equals('₹12.50'));
    });
  });
}
