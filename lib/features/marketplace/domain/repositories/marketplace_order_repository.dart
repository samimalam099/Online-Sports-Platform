import '../entities/cart_item.dart';
import '../entities/marketplace_enums.dart';
import '../entities/marketplace_order.dart';
import '../entities/shipping_address.dart';

abstract class MarketplaceOrderRepository {
  Future<MarketplaceOrder> createOrder({
    required String userId,
    required List<CartItem> items,
    required ShippingAddress shippingAddress,
    required String paymentMethod,
    String? couponCode,
    bool useWallet = false,
  });
  Future<MarketplaceOrder> verifyPaymentAndConfirmOrder({
    required String orderId,
    required String paymentId,
  });
  Future<List<MarketplaceOrder>> getOrders({
    required String userId,
    MarketplaceOrderStatus? status,
  });
  Future<MarketplaceOrder?> getOrderById(String orderId);
  Future<MarketplaceOrder> cancelOrder({
    required String orderId,
    required String reason,
  });
}
