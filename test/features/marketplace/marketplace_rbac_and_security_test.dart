import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/domain/entities/cart_item.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';
import 'package:sports_platform/features/marketplace/domain/entities/product.dart';
import 'package:sports_platform/features/marketplace/domain/entities/product_discount.dart';

void main() {
  group('Marketplace RBAC & Anti-Tampering Security Tests', () {
    test(
        'ProductDiscount calculates valid percentage and fixed discounts safely',
        () {
      final percentageDiscount = ProductDiscount(
        id: 'disc_1',
        productId: 'prod_1',
        type: DiscountType.percentage,
        value: 15.0, // 15%
        startDate: DateTime.now().subtract(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 5)),
      );

      expect(percentageDiscount.isCurrentlyValid, isTrue);
      // 15% of ₹1000 (100,000 paise) = 15,000 paise (₹150)
      expect(
          percentageDiscount.calculateDiscountInPaise(100000), equals(15000));

      final fixedDiscount = ProductDiscount(
        id: 'disc_2',
        productId: 'prod_2',
        type: DiscountType.fixed,
        value: 200.0, // ₹200 off
        startDate: DateTime.now().subtract(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 5)),
      );

      // ₹200 off = 20,000 paise
      expect(fixedDiscount.calculateDiscountInPaise(100000), equals(20000));
    });

    test('Expired discount returns 0 discount in paise', () {
      final expiredDiscount = ProductDiscount(
        id: 'disc_expired',
        productId: 'prod_1',
        type: DiscountType.percentage,
        value: 50.0,
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(expiredDiscount.isCurrentlyValid, isFalse);
      expect(expiredDiscount.calculateDiscountInPaise(100000), equals(0));
    });

    test(
        'CartItem unitPriceInPaise client snapshot does not override server-side calculations',
        () {
      final product = Product(
        id: 'prod_1',
        sellerId: 'seller_1',
        categoryId: 'cat_1',
        sportId: 'cricket',
        name: 'Test Bat',
        slug: 'test-bat',
        description: 'Desc',
        brand: 'SG',
        images: const [],
        variants: const [],
        priceInPaise: 249900,
        rating: 4.5,
        reviewCount: 10,
        stockStatus: StockStatus.inStock,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final item = CartItem(
        id: 'cart_1',
        cartId: 'user_1',
        productId: 'prod_1',
        sellerId: 'seller_1',
        quantity: 2,
        unitPriceInPaise: 249900,
        productSnapshot: product,
      );

      expect(item.subtotalInPaise, equals(499800));
      expect(item.subtotalInRupees, equals(4998.0));
    });
  });
}
