import 'payment_intent.dart';

class FinancialTransaction {
  final String id;
  final String userId;
  final String paymentIntentId;
  final String referenceType;
  final String referenceId;
  final int amountPaise;
  final String currency;
  final PaymentStatus status;
  final String providerTransactionId;
  final DateTime createdAt;
  final DateTime? completedAt;

  const FinancialTransaction({
    required this.id,
    required this.userId,
    required this.paymentIntentId,
    required this.referenceType,
    required this.referenceId,
    required this.amountPaise,
    this.currency = 'INR',
    required this.status,
    required this.providerTransactionId,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'paymentIntentId': paymentIntentId,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'amountPaise': amountPaise,
      'currency': currency,
      'status': status.name,
      'providerTransactionId': providerTransactionId,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) {
    return FinancialTransaction(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      paymentIntentId: json['paymentIntentId'] as String? ?? '',
      referenceType: json['referenceType'] as String? ?? '',
      referenceId: json['referenceId'] as String? ?? '',
      amountPaise: json['amountPaise'] as int? ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.success,
      ),
      providerTransactionId: json['providerTransactionId'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}
