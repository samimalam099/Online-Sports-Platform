enum EarningStatus {
  pending,
  available,
  paid,
  held,
  reversed,
}

class PartnerEarning {
  final String id;
  final String partnerId;
  final String referenceType; // academy, coach, tournament, seller
  final String referenceId;
  final double grossAmount;
  final double platformFee;
  final double netAmount;
  final EarningStatus status;
  final DateTime createdAt;

  const PartnerEarning({
    required this.id,
    required this.partnerId,
    required this.referenceType,
    required this.referenceId,
    required this.grossAmount,
    required this.platformFee,
    required this.netAmount,
    this.status = EarningStatus.available,
    required this.createdAt,
  });
}
