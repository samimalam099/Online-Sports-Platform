import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/cart_repository_impl.dart';
import 'package:sports_platform/features/marketplace/data/repositories/marketplace_order_repository_impl.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';
import 'package:sports_platform/features/marketplace/domain/entities/shipping_address.dart';

void main() {
  group('MarketplaceOrderRepository Checkout & Order Snapshot Tests', () {
    late MarketplaceOrderRepositoryImpl orderRepo;
    late CartRepositoryImpl cartRepo;

    setUp(() {
      final dataSource = MarketplaceLocalDataSource();
      orderRepo = MarketplaceOrderRepositoryImpl(dataSource);
      cartRepo = CartRepositoryImpl(dataSource);
    });

    test(
        'createOrder calculates subtotal, 18% GST tax, delivery fee, and creates item snapshots',
        () async {
      final cartItems = await cartRepo.addToCart(
        userId: 'usr_checkout_1',
        productId: 'prod_1',
        variantId: 'var_1_1',
        quantity: 1,
      );

      const address = ShippingAddress(
        id: 'addr_1',
        userId: 'usr_checkout_1',
        name: 'Rahul Sharma',
        phone: '9876543210',
        addressLine1: 'MG Road',
        city: 'Bengaluru',
        state: 'Karnataka',
        postalCode: '560001',
        isDefault: true,
      );

      final order = await orderRepo.createOrder(
        userId: 'usr_checkout_1',
        items: cartItems,
        shippingAddress: address,
        paymentMethod: 'UPI',
      );

      expect(order.orderNumber, contains('ORD-'));
      expect(order.subtotalInRupees, equals(2499.0));
      expect(order.deliveryFeeInRupees, equals(0.0)); // Free above ₹1500
      expect(order.taxInRupees, equals(449.82)); // 18% GST of 2499
      expect(order.totalInRupees, equals(2948.82));

      expect(order.items.first.productNameSnapshot, contains('Grade-1 Willow'));
      expect(order.items.first.variantSnapshot, contains('Size: SH'));

      final verifiedOrder = await orderRepo.verifyPaymentAndConfirmOrder(
        orderId: order.id,
        paymentId: 'pay_tx_99',
      );

      expect(
          verifiedOrder.paymentStatus, equals(MarketplacePaymentStatus.paid));
      expect(
          verifiedOrder.orderStatus, equals(MarketplaceOrderStatus.confirmed));
    });
  });
}
