import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/cart_repository_impl.dart';
import 'package:sports_platform/features/marketplace/data/repositories/marketplace_order_repository_impl.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';
import 'package:sports_platform/features/marketplace/domain/entities/shipping_address.dart';

void main() {
  group('Order Cancellation Tests', () {
    late MarketplaceOrderRepositoryImpl orderRepo;
    late CartRepositoryImpl cartRepo;

    setUp(() {
      final dataSource = MarketplaceLocalDataSource();
      orderRepo = MarketplaceOrderRepositoryImpl(dataSource);
      cartRepo = CartRepositoryImpl(dataSource);
    });

    test('cancelOrder updates order status to cancelled with reason', () async {
      final items = await cartRepo.addToCart(
        userId: 'usr_cancel_1',
        productId: 'prod_2',
        quantity: 1,
      );

      const address = ShippingAddress(
        id: 'addr_1',
        userId: 'usr_cancel_1',
        name: 'John Player',
        phone: '9876543210',
        addressLine1: 'Indiranagar',
        city: 'Bengaluru',
        state: 'Karnataka',
        postalCode: '560038',
        isDefault: true,
      );

      final order = await orderRepo.createOrder(
        userId: 'usr_cancel_1',
        items: items,
        shippingAddress: address,
        paymentMethod: 'COD',
      );

      final cancelledOrder = await orderRepo.cancelOrder(
        orderId: order.id,
        reason: 'Ordered wrong shoe size by mistake.',
      );

      expect(
          cancelledOrder.orderStatus, equals(MarketplaceOrderStatus.cancelled));
      expect(cancelledOrder.cancellationReason, contains('wrong shoe size'));
    });
  });
}
