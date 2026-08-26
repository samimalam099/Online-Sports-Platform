enum PaymentPurpose {
  groundBooking,
  academyMembership,
  academyFee,
  coachBooking,
  tournamentRegistration,
  marketplaceOrder,
  subscription,
}

enum PaymentStatus {
  created,
  pending,
  processing,
  success,
  failed,
  cancelled,
  expired,
  refunded,
  partiallyRefunded,
}

class PaymentIntent {
  final String id;
  final String userId;
  final PaymentPurpose purpose;
  final String referenceType;
  final String referenceId;
  final int amountPaise;
  final String currency;
  final PaymentStatus status;
  final String provider; // e.g. razorpay, mock
  final DateTime createdAt;
  final DateTime expiresAt;

  const PaymentIntent({
    required this.id,
    required this.userId,
    required this.purpose,
    required this.referenceType,
    required this.referenceId,
    required this.amountPaise,
    this.currency = 'INR',
    this.status = PaymentStatus.created,
    required this.provider,
    required this.createdAt,
    required this.expiresAt,
  });

  bool get isSuccessful => status == PaymentStatus.success;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'purpose': purpose.name,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'amountPaise': amountPaise,
      'currency': currency,
      'status': status.name,
      'provider': provider,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  factory PaymentIntent.fromJson(Map<String, dynamic> json) {
    return PaymentIntent(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      purpose: PaymentPurpose.values.firstWhere(
        (e) => e.name == json['purpose'],
        orElse: () => PaymentPurpose.groundBooking,
      ),
      referenceType: json['referenceType'] as String? ?? '',
      referenceId: json['referenceId'] as String? ?? '',
      amountPaise: json['amountPaise'] as int? ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.created,
      ),
      provider: json['provider'] as String? ?? 'mock',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : DateTime.now().add(const Duration(minutes: 15)),
    );
  }
}
