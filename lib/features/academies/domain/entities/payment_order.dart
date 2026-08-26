import 'booking_enums.dart';

class PaymentOrder {
  final String id;
  final String userId;
  final String bookingId;
  final String orderId;
  final String transactionId;
  final int amountInPaise;
  final String currency;
  final PaymentStatus status;
  final String gateway;
  final DateTime createdAt;

  const PaymentOrder({
    required this.id,
    required this.userId,
    required this.bookingId,
    required this.orderId,
    required this.transactionId,
    required this.amountInPaise,
    this.currency = 'INR',
    required this.status,
    this.gateway = 'RAZORPAY_MOCK',
    required this.createdAt,
  });
}
