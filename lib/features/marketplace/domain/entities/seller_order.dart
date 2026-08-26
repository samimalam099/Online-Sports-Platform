import 'marketplace_enums.dart';

class SellerOrderItemSnapshot {
  final String variantId;
  final String productName;
  final int quantity;
  final int unitPriceInPaise;
  final int totalPriceInPaise;

  const SellerOrderItemSnapshot({
    required this.variantId,
    required this.productName,
    required this.quantity,
    required this.unitPriceInPaise,
    required this.totalPriceInPaise,
  });

  double get totalPriceInRupees => totalPriceInPaise / 100.0;

  Map<String, dynamic> toJson() => {
        'variantId': variantId,
        'productName': productName,
        'quantity': quantity,
        'unitPriceInPaise': unitPriceInPaise,
        'totalPriceInPaise': totalPriceInPaise,
      };

  factory SellerOrderItemSnapshot.fromJson(Map<String, dynamic> json) =>
      SellerOrderItemSnapshot(
        variantId: json['variantId'] as String,
        productName: json['productName'] as String,
        quantity: json['quantity'] as int,
        unitPriceInPaise: json['unitPriceInPaise'] as int,
        totalPriceInPaise: json['totalPriceInPaise'] as int,
      );
}

class SellerOrder {
  final String id;
  final String orderId;
  final String sellerId;
  final MarketplaceOrderStatus status;
  final int subtotalInPaise;
  final int commissionInPaise; // Platform fee (2%)
  final int netAmountInPaise; // subtotal - commission
  final List<SellerOrderItemSnapshot> items;
  final DateTime createdAt;

  const SellerOrder({
    required this.id,
    required this.orderId,
    required this.sellerId,
    required this.status,
    required this.subtotalInPaise,
    required this.commissionInPaise,
    required this.netAmountInPaise,
    required this.items,
    required this.createdAt,
  });

  double get subtotalInRupees => subtotalInPaise / 100.0;
  double get commissionInRupees => commissionInPaise / 100.0;
  double get netAmountInRupees => netAmountInPaise / 100.0;

  SellerOrder copyWith({
    String? id,
    String? orderId,
    String? sellerId,
    MarketplaceOrderStatus? status,
    int? subtotalInPaise,
    int? commissionInPaise,
    int? netAmountInPaise,
    List<SellerOrderItemSnapshot>? items,
    DateTime? createdAt,
  }) {
    return SellerOrder(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      sellerId: sellerId ?? this.sellerId,
      status: status ?? this.status,
      subtotalInPaise: subtotalInPaise ?? this.subtotalInPaise,
      commissionInPaise: commissionInPaise ?? this.commissionInPaise,
      netAmountInPaise: netAmountInPaise ?? this.netAmountInPaise,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderId': orderId,
        'sellerId': sellerId,
        'status': status.name,
        'subtotalInPaise': subtotalInPaise,
        'commissionInPaise': commissionInPaise,
        'netAmountInPaise': netAmountInPaise,
        'items': items.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory SellerOrder.fromJson(Map<String, dynamic> json) => SellerOrder(
        id: json['id'] as String,
        orderId: json['orderId'] as String,
        sellerId: json['sellerId'] as String,
        status: MarketplaceOrderStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => MarketplaceOrderStatus.confirmed,
        ),
        subtotalInPaise: json['subtotalInPaise'] as int,
        commissionInPaise: json['commissionInPaise'] as int,
        netAmountInPaise: json['netAmountInPaise'] as int,
        items: (json['items'] as List)
            .map((e) =>
                SellerOrderItemSnapshot.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
