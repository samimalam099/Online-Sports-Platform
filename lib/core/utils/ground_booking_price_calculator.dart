class GroundBookingPriceBreakdown {
  final int baseSlotPriceInPaise;
  final int equipmentFeeInPaise;
  final int subtotalInPaise;
  final int platformFeeInPaise;
  final int taxInPaise;
  final int totalInPaise;

  const GroundBookingPriceBreakdown({
    required this.baseSlotPriceInPaise,
    required this.equipmentFeeInPaise,
    required this.subtotalInPaise,
    required this.platformFeeInPaise,
    required this.taxInPaise,
    required this.totalInPaise,
  });

  String get baseSlotPriceRupees =>
      GroundBookingPriceCalculator.formatPaiseToRupees(baseSlotPriceInPaise);
  String get equipmentFeeRupees =>
      GroundBookingPriceCalculator.formatPaiseToRupees(equipmentFeeInPaise);
  String get subtotalRupees =>
      GroundBookingPriceCalculator.formatPaiseToRupees(subtotalInPaise);
  String get platformFeeRupees =>
      GroundBookingPriceCalculator.formatPaiseToRupees(platformFeeInPaise);
  String get taxRupees =>
      GroundBookingPriceCalculator.formatPaiseToRupees(taxInPaise);
  String get totalRupees =>
      GroundBookingPriceCalculator.formatPaiseToRupees(totalInPaise);
}

class GroundBookingPriceCalculator {
  static const double platformFeePercentage = 0.0; // No platform fee
  static const double gstTaxPercentage = 0.0; // No GST charged

  static GroundBookingPriceBreakdown calculateBreakdown({
    required int baseSlotPriceInPaise,
    int equipmentFeeInPaise = 0,
    double platformFeePercent = platformFeePercentage,
    double taxPercent = gstTaxPercentage,
  }) {
    final subtotal = baseSlotPriceInPaise + equipmentFeeInPaise;
    final platformFee = (subtotal * platformFeePercent).round();
    final tax = ((subtotal + platformFee) * taxPercent).round();
    final total = subtotal + platformFee + tax;

    return GroundBookingPriceBreakdown(
      baseSlotPriceInPaise: baseSlotPriceInPaise,
      equipmentFeeInPaise: equipmentFeeInPaise,
      subtotalInPaise: subtotal,
      platformFeeInPaise: platformFee,
      taxInPaise: tax,
      totalInPaise: total,
    );
  }

  static int rupeesToPaise(double rupees) {
    return (rupees * 100).round();
  }

  static double paiseToRupees(int paise) {
    return paise / 100.0;
  }

  static String formatPaiseToRupees(int paise) {
    final rupees = paise / 100.0;
    if (paise % 100 == 0) {
      return '₹${rupees.toInt()}';
    } else {
      return '₹${rupees.toStringAsFixed(2)}';
    }
  }
}
