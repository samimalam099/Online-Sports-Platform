class CoachEarningsSummary {
  final double grossAmount;
  final double platformFee;
  final double netAmount;
  final String currency;
  final String period;

  const CoachEarningsSummary({
    required this.grossAmount,
    required this.platformFee,
    required this.netAmount,
    this.currency = 'INR',
    required this.period,
  });
}
