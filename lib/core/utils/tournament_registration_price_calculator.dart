class TournamentRegistrationPriceBreakdown {
  final int baseEntryFeeInPaise;
  final int platformFeeInPaise;
  final int taxInPaise;
  final int totalInPaise;

  const TournamentRegistrationPriceBreakdown({
    required this.baseEntryFeeInPaise,
    required this.platformFeeInPaise,
    required this.taxInPaise,
    required this.totalInPaise,
  });

  String get baseEntryFeeRupees =>
      TournamentRegistrationPriceCalculator.formatPaiseToRupees(
          baseEntryFeeInPaise);
  String get platformFeeRupees =>
      TournamentRegistrationPriceCalculator.formatPaiseToRupees(
          platformFeeInPaise);
  String get taxRupees =>
      TournamentRegistrationPriceCalculator.formatPaiseToRupees(taxInPaise);
  String get totalRupees =>
      TournamentRegistrationPriceCalculator.formatPaiseToRupees(totalInPaise);
}

class TournamentRegistrationPriceCalculator {
  static const double platformFeePercentage = 0.0; // No platform fee
  static const double gstTaxPercentage = 0.0; // No GST charged

  static TournamentRegistrationPriceBreakdown calculateBreakdown({
    required int baseEntryFeeInPaise,
    double platformFeePercent = platformFeePercentage,
    double taxPercent = gstTaxPercentage,
  }) {
    final platformFee = (baseEntryFeeInPaise * platformFeePercent).round();
    final tax = ((baseEntryFeeInPaise + platformFee) * taxPercent).round();
    final total = baseEntryFeeInPaise + platformFee + tax;

    return TournamentRegistrationPriceBreakdown(
      baseEntryFeeInPaise: baseEntryFeeInPaise,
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
