import 'marketplace_enums.dart';
import 'seller_order.dart';
import 'shipping_address.dart';

class MarketplaceOrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String? variantId;
  final String sellerId;
  final String productNameSnapshot;
  final String? variantSnapshot;
  final String productImageSnapshot;
  final int quantity;
  final int unitPriceInPaise;

  const MarketplaceOrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    this.variantId,
    required this.sellerId,
    required this.productNameSnapshot,
    this.variantSnapshot,
    required this.productImageSnapshot,
    required this.quantity,
    required this.unitPriceInPaise,
  });

  int get subtotalInPaise => unitPriceInPaise * quantity;
  double get unitPriceInRupees => unitPriceInPaise / 100.0;
  double get subtotalInRupees => subtotalInPaise / 100.0;
}

class MarketplaceOrder {
  final String id;
  final String orderNumber;
  final String userId;
  final List<MarketplaceOrderItem> items;
  final List<SellerOrder> sellerOrders;
  final ShippingAddress shippingAddress;
  final int subtotalInPaise;
  final int discountInPaise;
  final int deliveryFeeInPaise;
  final int taxInPaise;
  final int totalInPaise;
  final String currency;
  final String paymentId;
  final MarketplacePaymentStatus paymentStatus;
  final MarketplaceOrderStatus orderStatus;
  final String? cancellationReason;
  final int refundAmountInPaise;
  final String? refundStatus;
  final int walletAmountAppliedInPaise;
  final String? paymentMethod;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MarketplaceOrder({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.items,
    this.sellerOrders = const [],
    required this.shippingAddress,
    required this.subtotalInPaise,
    required this.discountInPaise,
    required this.deliveryFeeInPaise,
    required this.taxInPaise,
    required this.totalInPaise,
    this.currency = 'INR',
    required this.paymentId,
    required this.paymentStatus,
    required this.orderStatus,
    this.cancellationReason,
    this.refundAmountInPaise = 0,
    this.refundStatus,
    this.walletAmountAppliedInPaise = 0,
    this.paymentMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  double get subtotalInRupees => subtotalInPaise / 100.0;
  double get discountInRupees => discountInPaise / 100.0;
  double get deliveryFeeInRupees => deliveryFeeInPaise / 100.0;
  double get taxInRupees => taxInPaise / 100.0;
  double get totalInRupees => totalInPaise / 100.0;

  MarketplaceOrder copyWith({
    String? id,
    String? orderNumber,
    String? userId,
    List<MarketplaceOrderItem>? items,
    List<SellerOrder>? sellerOrders,
    ShippingAddress? shippingAddress,
    int? subtotalInPaise,
    int? discountInPaise,
    int? deliveryFeeInPaise,
    int? taxInPaise,
    int? totalInPaise,
    String? currency,
    String? paymentId,
    MarketplacePaymentStatus? paymentStatus,
    MarketplaceOrderStatus? orderStatus,
    String? cancellationReason,
    int? refundAmountInPaise,
    String? refundStatus,
    int? walletAmountAppliedInPaise,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MarketplaceOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      sellerOrders: sellerOrders ?? this.sellerOrders,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      subtotalInPaise: subtotalInPaise ?? this.subtotalInPaise,
      discountInPaise: discountInPaise ?? this.discountInPaise,
      deliveryFeeInPaise: deliveryFeeInPaise ?? this.deliveryFeeInPaise,
      taxInPaise: taxInPaise ?? this.taxInPaise,
      totalInPaise: totalInPaise ?? this.totalInPaise,
      currency: currency ?? this.currency,
      paymentId: paymentId ?? this.paymentId,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      orderStatus: orderStatus ?? this.orderStatus,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      refundAmountInPaise: refundAmountInPaise ?? this.refundAmountInPaise,
      refundStatus: refundStatus ?? this.refundStatus,
      walletAmountAppliedInPaise:
          walletAmountAppliedInPaise ?? this.walletAmountAppliedInPaise,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
