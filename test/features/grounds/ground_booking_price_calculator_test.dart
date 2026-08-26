import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/utils/ground_booking_price_calculator.dart';

void main() {
  group('GroundBookingPriceCalculator Tests', () {
    test(
        'calculateBreakdown computes base slot, equipment, platform fee (2%), GST (18%), and total',
        () {
      // Base slot: ₹400 (40,000 paise), Equipment: ₹100 (10,000 paise)
      // Subtotal: 50,000 paise
      // Platform fee: 2% of 50,000 = 1,000 paise
      // Tax: 18% of (50,000 + 1,000 = 51,000) = 9,180 paise
      // Total: 50,000 + 1,000 + 9,180 = 60,180 paise (₹601.80)
      final breakdown = GroundBookingPriceCalculator.calculateBreakdown(
        baseSlotPriceInPaise: 40000,
        equipmentFeeInPaise: 10000,
      );

      expect(breakdown.baseSlotPriceInPaise, 40000);
      expect(breakdown.equipmentFeeInPaise, 10000);
      expect(breakdown.subtotalInPaise, 50000);
      expect(breakdown.platformFeeInPaise, 1000);
      expect(breakdown.taxInPaise, 9180);
      expect(breakdown.totalInPaise, 60180);

      expect(breakdown.baseSlotPriceRupees, '₹400');
      expect(breakdown.equipmentFeeRupees, '₹100');
      expect(breakdown.subtotalRupees, '₹500');
      expect(breakdown.platformFeeRupees, '₹10');
      expect(breakdown.taxRupees, '₹91.80');
      expect(breakdown.totalRupees, '₹601.80');
    });

    test('formatPaiseToRupees formats zero decimals for whole rupees', () {
      expect(GroundBookingPriceCalculator.formatPaiseToRupees(40000), '₹400');
      expect(
          GroundBookingPriceCalculator.formatPaiseToRupees(40050), '₹400.50');
      expect(GroundBookingPriceCalculator.formatPaiseToRupees(0), '₹0');
    });

    test(
        'rupeesToPaise converts double rupees to integer paise without floating point issues',
        () {
      expect(GroundBookingPriceCalculator.rupeesToPaise(400.0), 40000);
      expect(GroundBookingPriceCalculator.rupeesToPaise(400.50), 40050);
    });
  });
}
