abstract class AdmissionPriceCalculator {
  static const double platformFeePercentage = 0.0; // No platform fee
  static const double gstPercentage = 0.0; // No GST charged

  /// Converts INR Rupees to minor currency units (Paise).
  static int rupeesToPaise(double rupees) {
    return (rupees * 100).round();
  }

  /// Converts minor currency units (Paise) to INR Rupees.
  static double paiseToRupees(int paise) {
    return paise / 100.0;
  }

  /// Formats Paise into clean INR currency string (e.g. ₹2,000 or ₹2,407.20).
  static String formatPaiseToRupees(int paise) {
    final rupees = paiseToRupees(paise);
    if (rupees % 1 == 0) {
      return '₹${rupees.toInt()}';
    }
    return '₹${rupees.toStringAsFixed(2)}';
  }

  /// Calculates complete price breakdown in minor currency units (Paise).
  static Map<String, int> calculateBreakdown({
    required double basePriceInRupees,
    double discountInRupees = 0.0,
  }) {
    final basePaise = rupeesToPaise(basePriceInRupees);
    final discountPaise = rupeesToPaise(discountInRupees);

    final netBasePaise = (basePaise - discountPaise).clamp(0, 99999999);
    final platformFeePaise = (netBasePaise * platformFeePercentage).round();
    final taxPaise =
        ((netBasePaise + platformFeePaise) * gstPercentage).round();
    final totalPaise = netBasePaise + platformFeePaise + taxPaise;

    return {
      'basePaise': basePaise,
      'discountPaise': discountPaise,
      'platformFeePaise': platformFeePaise,
      'taxPaise': taxPaise,
      'totalPaise': totalPaise,
    };
  }
}
