class Invoice {
  final String id;
  final String invoiceNumber;
  final String userId;
  final String referenceType;
  final String referenceId;
  final double amount;
  final double tax;
  final String currency;
  final String status; // issued, paid, void
  final DateTime issuedAt;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.userId,
    required this.referenceType,
    required this.referenceId,
    required this.amount,
    required this.tax,
    this.currency = 'INR',
    this.status = 'paid',
    required this.issuedAt,
  });
}
