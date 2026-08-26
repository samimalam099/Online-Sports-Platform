import 'marketplace_enums.dart';

class InventoryReservation {
  final String id;
  final String variantId;
  final String? orderId;
  final int quantity;
  final DateTime expiresAt;
  final ReservationStatus status;

  const InventoryReservation({
    required this.id,
    required this.variantId,
    this.orderId,
    required this.quantity,
    required this.expiresAt,
    required this.status,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isActive => status == ReservationStatus.active && !isExpired;

  InventoryReservation copyWith({
    String? id,
    String? variantId,
    String? orderId,
    int? quantity,
    DateTime? expiresAt,
    ReservationStatus? status,
  }) {
    return InventoryReservation(
      id: id ?? this.id,
      variantId: variantId ?? this.variantId,
      orderId: orderId ?? this.orderId,
      quantity: quantity ?? this.quantity,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'variantId': variantId,
      if (orderId != null) 'orderId': orderId,
      'quantity': quantity,
      'expiresAt': expiresAt.toIso8601String(),
      'status': status.name,
    };
  }

  factory InventoryReservation.fromJson(Map<String, dynamic> json) {
    return InventoryReservation(
      id: json['id'] as String,
      variantId: json['variantId'] as String,
      orderId: json['orderId'] as String?,
      quantity: json['quantity'] as int,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      status: ReservationStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ReservationStatus.active,
      ),
    );
  }
}
