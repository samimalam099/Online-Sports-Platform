class FeeBreakdown {
  final double grossAmount;
  final double platformFee;
  final double tax;
  final double partnerAmount;
  final double refundAmount;

  const FeeBreakdown({
    required this.grossAmount,
    required this.platformFee,
    required this.tax,
    required this.partnerAmount,
    this.refundAmount = 0.0,
  });

  factory FeeBreakdown.calculate({
    required double baseAmount,
    double platformFeeRate = 0.02, // 2%
    double taxRate = 0.18, // 18% GST
  }) {
    final platformFee = baseAmount * platformFeeRate;
    final tax = (baseAmount + platformFee) * taxRate;
    final gross = baseAmount + platformFee + tax;
    final partner = baseAmount;

    return FeeBreakdown(
      grossAmount: gross,
      platformFee: platformFee,
      tax: tax,
      partnerAmount: partner,
    );
  }
}
