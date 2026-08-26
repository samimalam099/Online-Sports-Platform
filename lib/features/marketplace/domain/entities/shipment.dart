import 'marketplace_enums.dart';

class Shipment {
  final String id;
  final String orderId;
  final String provider;
  final String trackingNumber;
  final ShipmentStatus status;
  final DateTime? estimatedDelivery;
  final DateTime createdAt;

  const Shipment({
    required this.id,
    required this.orderId,
    required this.provider,
    required this.trackingNumber,
    required this.status,
    this.estimatedDelivery,
    required this.createdAt,
  });

  Shipment copyWith({
    String? id,
    String? orderId,
    String? provider,
    String? trackingNumber,
    ShipmentStatus? status,
    DateTime? estimatedDelivery,
    DateTime? createdAt,
  }) {
    return Shipment(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      provider: provider ?? this.provider,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      status: status ?? this.status,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'provider': provider,
      'trackingNumber': trackingNumber,
      'status': status.name,
      if (estimatedDelivery != null)
        'estimatedDelivery': estimatedDelivery!.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Shipment.fromJson(Map<String, dynamic> json) {
    return Shipment(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      provider: json['provider'] as String,
      trackingNumber: json['trackingNumber'] as String,
      status: ShipmentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ShipmentStatus.pending,
      ),
      estimatedDelivery: json['estimatedDelivery'] != null
          ? DateTime.parse(json['estimatedDelivery'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
