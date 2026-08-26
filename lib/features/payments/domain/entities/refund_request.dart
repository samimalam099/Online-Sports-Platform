enum RefundStatus {
  requested,
  approved,
  processing,
  completed,
  rejected,
}

class RefundRequest {
  final String id;
  final String paymentId;
  final String referenceType;
  final String referenceId;
  final double amount;
  final String reason;
  final RefundStatus status;
  final String requestedBy;
  final DateTime createdAt;

  const RefundRequest({
    required this.id,
    required this.paymentId,
    required this.referenceType,
    required this.referenceId,
    required this.amount,
    required this.reason,
    this.status = RefundStatus.requested,
    required this.requestedBy,
    required this.createdAt,
  });
}
