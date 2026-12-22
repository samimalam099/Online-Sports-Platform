class CoachBookingPriceBreakdown {
  final int basePriceInPaise;
  final int platformFeeInPaise;
  final int taxInPaise;
  final int totalInPaise;

  const CoachBookingPriceBreakdown({
    required this.basePriceInPaise,
    required this.platformFeeInPaise,
    required this.taxInPaise,
    required this.totalInPaise,
  });

  String get basePriceRupees =>
      CoachBookingPriceCalculator.formatPaiseToRupees(basePriceInPaise);
  String get platformFeeRupees =>
      CoachBookingPriceCalculator.formatPaiseToRupees(platformFeeInPaise);
  String get taxRupees =>
      CoachBookingPriceCalculator.formatPaiseToRupees(taxInPaise);
  String get totalRupees =>
      CoachBookingPriceCalculator.formatPaiseToRupees(totalInPaise);
}

class CoachBookingPriceCalculator {
  static const double platformFeePercentage = 0.0; // No platform fee
  static const double gstTaxPercentage = 0.0; // No GST charged

  static CoachBookingPriceBreakdown calculateBreakdown({
    required int basePriceInPaise,
    double platformFeePercent = platformFeePercentage,
    double taxPercent = gstTaxPercentage,
  }) {
    final platformFee = (basePriceInPaise * platformFeePercent).round();
    final tax = ((basePriceInPaise + platformFee) * taxPercent).round();
    final total = basePriceInPaise + platformFee + tax;

    return CoachBookingPriceBreakdown(
      basePriceInPaise: basePriceInPaise,
      platformFeeInPaise: platformFee,
      taxInPaise: tax,
      totalInPaise: total,
    );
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
