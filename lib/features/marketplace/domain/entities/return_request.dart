import 'marketplace_enums.dart';

class ReturnRequest {
  final String id;
  final String orderId;
  final String orderItemId;
  final String userId;
  final String reason;
  final ReturnStatus status;
  final int refundAmountInPaise;
  final DateTime requestedAt;
  final DateTime? resolvedAt;

  const ReturnRequest({
    required this.id,
    required this.orderId,
    required this.orderItemId,
    required this.userId,
    required this.reason,
    required this.status,
    required this.refundAmountInPaise,
    required this.requestedAt,
    this.resolvedAt,
  });

  double get refundAmountInRupees => refundAmountInPaise / 100.0;

  ReturnRequest copyWith({
    String? id,
    String? orderId,
    String? orderItemId,
    String? userId,
    String? reason,
    ReturnStatus? status,
    int? refundAmountInPaise,
    DateTime? requestedAt,
    DateTime? resolvedAt,
  }) {
    return ReturnRequest(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      orderItemId: orderItemId ?? this.orderItemId,
      userId: userId ?? this.userId,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      refundAmountInPaise: refundAmountInPaise ?? this.refundAmountInPaise,
      requestedAt: requestedAt ?? this.requestedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderId': orderId,
        'orderItemId': orderItemId,
        'userId': userId,
        'reason': reason,
        'status': status.name,
        'refundAmountInPaise': refundAmountInPaise,
        'requestedAt': requestedAt.toIso8601String(),
        if (resolvedAt != null) 'resolvedAt': resolvedAt!.toIso8601String(),
      };

  factory ReturnRequest.fromJson(Map<String, dynamic> json) => ReturnRequest(
        id: json['id'] as String,
        orderId: json['orderId'] as String,
        orderItemId: json['orderItemId'] as String,
        userId: json['userId'] as String,
        reason: json['reason'] as String,
        status: ReturnStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ReturnStatus.requested,
        ),
        refundAmountInPaise: json['refundAmountInPaise'] as int,
        requestedAt: DateTime.parse(json['requestedAt'] as String),
        resolvedAt: json['resolvedAt'] != null
            ? DateTime.parse(json['resolvedAt'] as String)
            : null,
      );
}
