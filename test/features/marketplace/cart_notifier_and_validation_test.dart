import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/cart_repository_impl.dart';

void main() {
  group('CartRepository & Server-Authoritative Validation Tests', () {
    late CartRepositoryImpl cartRepo;

    setUp(() {
      final dataSource = MarketplaceLocalDataSource();
      cartRepo = CartRepositoryImpl(dataSource);
    });

    test('addToCart, updateQuantity, and removeFromCart update cart state',
        () async {
      final items1 = await cartRepo.addToCart(
        userId: 'usr_1',
        productId: 'prod_1',
        variantId: 'var_1_1',
        quantity: 2,
      );

      expect(items1.length, equals(1));
      expect(items1.first.quantity, equals(2));
      expect(items1.first.subtotalInRupees, equals(4998.0));

      final items2 = await cartRepo.updateQuantity(
        userId: 'usr_1',
        cartItemId: items1.first.id,
        quantity: 3,
      );

      expect(items2.first.quantity, equals(3));

      final items3 = await cartRepo.removeFromCart(
        userId: 'usr_1',
        cartItemId: items1.first.id,
      );

      expect(items3.isEmpty, isTrue);
    });

    test('validateCart returns valid result for available products', () async {
      await cartRepo.addToCart(
        userId: 'usr_2',
        productId: 'prod_2',
        variantId: 'var_2_1',
        quantity: 1,
      );

      final val = await cartRepo.validateCart('usr_2');
      expect(val.isValid, isTrue);
      expect(val.updatedItems.isNotEmpty, isTrue);
    });
  });
}
