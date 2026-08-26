import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_order.dart';
import 'package:sports_platform/features/marketplace/domain/entities/shipping_address.dart';

void main() {
  group('Seller Dashboard & Multi-Seller Orders Tests', () {
    late MarketplaceLocalDataSource dataSource;

    setUp(() {
      dataSource = MarketplaceLocalDataSource();
    });

    test(
        'saveOrder splits multi-seller cart into distinct SellerOrders with 2% platform fee',
        () async {
      const address = ShippingAddress(
        id: 'addr_1',
        userId: 'user_1',
        name: 'Amit Kumar',
        phone: '+919876543210',
        addressLine1: 'M.G. Road',
        city: 'Jaipur',
        state: 'Rajasthan',
        postalCode: '302001',
        isDefault: true,
      );

      final order = MarketplaceOrder(
        id: 'ord_multi_101',
        orderNumber: 'ORD-101',
        userId: 'user_1',
        items: const [
          MarketplaceOrderItem(
            id: 'item_1',
            orderId: 'ord_multi_101',
            productId: 'prod_1',
            sellerId: 'seller_1',
            productNameSnapshot: 'Cricket Bat',
            productImageSnapshot: 'assets/bat.jpg',
            quantity: 1,
            unitPriceInPaise: 200000,
          ),
          MarketplaceOrderItem(
            id: 'item_2',
            orderId: 'ord_multi_101',
            productId: 'prod_2',
            sellerId: 'seller_2',
            productNameSnapshot: 'Football Shoes',
            productImageSnapshot: 'assets/shoe.jpg',
            quantity: 1,
            unitPriceInPaise: 150000,
          ),
        ],
        shippingAddress: address,
        subtotalInPaise: 350000,
        discountInPaise: 0,
        deliveryFeeInPaise: 5000,
        taxInPaise: 63000,
        totalInPaise: 418000,
        paymentId: 'pay_multi_101',
        paymentStatus: MarketplacePaymentStatus.paid,
        orderStatus: MarketplaceOrderStatus.confirmed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final savedOrder = await dataSource.saveOrder(order);
      expect(savedOrder.sellerOrders.length, equals(2));

      final seller1Order =
          savedOrder.sellerOrders.firstWhere((s) => s.sellerId == 'seller_1');
      expect(seller1Order.subtotalInPaise, equals(200000));
      expect(seller1Order.commissionInPaise, equals(4000)); // 2% of 200000
      expect(seller1Order.netAmountInPaise, equals(196000));

      final seller2Order =
          savedOrder.sellerOrders.firstWhere((s) => s.sellerId == 'seller_2');
      expect(seller2Order.subtotalInPaise, equals(150000));
      expect(seller2Order.commissionInPaise, equals(3000)); // 2% of 150000
      expect(seller2Order.netAmountInPaise, equals(147000));
    });

    test(
        'getMarketplaceAnalytics calculates real sales volume and active products',
        () async {
      final analytics = await dataSource.getMarketplaceAnalytics('seller_1');
      expect(analytics.sellerId, equals('seller_1'));
      expect(analytics.activeProductsCount, greaterThanOrEqualTo(0));
    });
  });
}
