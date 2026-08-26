import '../../domain/entities/cart_item.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/marketplace_order.dart';
import '../../domain/entities/shipping_address.dart';
import '../../domain/repositories/marketplace_order_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class MarketplaceOrderRepositoryImpl implements MarketplaceOrderRepository {
  final MarketplaceLocalDataSource _dataSource;

  MarketplaceOrderRepositoryImpl(this._dataSource);

  @override
  Future<MarketplaceOrder> createOrder({
    required String userId,
    required List<CartItem> items,
    required ShippingAddress shippingAddress,
    required String paymentMethod,
  }) async {
    final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';
    final orderNum =
        'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    var subtotal = 0;
    final orderItems = <MarketplaceOrderItem>[];

    for (final cartItem in items) {
      subtotal += cartItem.subtotalInPaise;
      orderItems.add(
        MarketplaceOrderItem(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}_${cartItem.id}',
          orderId: orderId,
          productId: cartItem.productId,
          variantId: cartItem.variantId,
          sellerId: cartItem.sellerId,
          productNameSnapshot: cartItem.productSnapshot.name,
          variantSnapshot: cartItem.variantSnapshot?.name,
          productImageSnapshot: cartItem.productSnapshot.primaryImageUrl,
          quantity: cartItem.quantity,
          unitPriceInPaise: cartItem.unitPriceInPaise,
        ),
      );
    }

    final deliveryFee =
        subtotal > 150000 ? 0 : 9900; // Free delivery above ₹1500
    final tax = (subtotal * 0.18).round(); // 18% GST configuration-driven
    final discount = 0;
    final total = subtotal + deliveryFee + tax - discount;

    final order = MarketplaceOrder(
      id: orderId,
      orderNumber: orderNum,
      userId: userId,
      items: orderItems,
      shippingAddress: shippingAddress,
      subtotalInPaise: subtotal,
      discountInPaise: discount,
      deliveryFeeInPaise: deliveryFee,
      taxInPaise: tax,
      totalInPaise: total,
      paymentId: 'pay_pending_${DateTime.now().millisecondsSinceEpoch}',
      paymentStatus: MarketplacePaymentStatus.pending,
      orderStatus: MarketplaceOrderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _dataSource.saveOrder(order);
    await _dataSource.clearCart(userId);

    return order;
  }

  @override
  Future<MarketplaceOrder> verifyPaymentAndConfirmOrder({
    required String orderId,
    required String paymentId,
  }) async {
    final order = await _dataSource.getOrderById(orderId);
    if (order == null) throw Exception('Order $orderId not found');

    final updated = order.copyWith(
      paymentId: paymentId,
      paymentStatus: MarketplacePaymentStatus.paid,
      orderStatus: MarketplaceOrderStatus.confirmed,
      updatedAt: DateTime.now(),
    );

    return _dataSource.updateOrder(updated);
  }

  @override
  Future<List<MarketplaceOrder>> getOrders({
    required String userId,
    MarketplaceOrderStatus? status,
  }) {
    return _dataSource.getOrders(userId: userId, status: status);
  }

  @override
  Future<MarketplaceOrder?> getOrderById(String orderId) {
    return _dataSource.getOrderById(orderId);
  }

  @override
  Future<MarketplaceOrder> cancelOrder({
    required String orderId,
    required String reason,
  }) async {
    final order = await _dataSource.getOrderById(orderId);
    if (order == null) throw Exception('Order $orderId not found');

    if (order.orderStatus == MarketplaceOrderStatus.delivered ||
        order.orderStatus == MarketplaceOrderStatus.shipped) {
      throw Exception(
          'Cannot cancel order in ${order.orderStatus.name} state.');
    }

    final updated = order.copyWith(
      orderStatus: MarketplaceOrderStatus.cancelled,
      cancellationReason: reason,
      updatedAt: DateTime.now(),
    );

    return _dataSource.updateOrder(updated);
  }
}
