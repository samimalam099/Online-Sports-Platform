class CancellationPolicy {
  final String id;
  final String academyId;
  final int cancellationWindowHours;
  final double refundPercentage; // e.g. 100.0 for full, 50.0 for 50% refund
  final String rulesDescription;

  const CancellationPolicy({
    required this.id,
    required this.academyId,
    this.cancellationWindowHours = 24,
    this.refundPercentage = 100.0,
    this.rulesDescription =
        'Full refund if cancelled at least 24 hours before batch start date.',
  });
}
