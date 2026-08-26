class PaymentWebhookEvent {
  final String eventId;
  final String provider;
  final String eventType; // e.g. payment.success, refund.success
  final Map<String, dynamic> payload;
  final DateTime receivedAt;
  final DateTime? processedAt;
  final String status; // processed, ignored_duplicate, failed

  const PaymentWebhookEvent({
    required this.eventId,
    required this.provider,
    required this.eventType,
    required this.payload,
    required this.receivedAt,
    this.processedAt,
    this.status = 'processed',
  });
}
