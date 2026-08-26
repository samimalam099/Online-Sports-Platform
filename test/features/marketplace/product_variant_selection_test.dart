import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/product_repository_impl.dart';

void main() {
  group('Product Variant & Pricing Tests', () {
    late ProductRepositoryImpl productRepo;

    setUp(() {
      final dataSource = MarketplaceLocalDataSource();
      productRepo = ProductRepositoryImpl(dataSource);
    });

    test('product returns variants with attributes and stock quantity',
        () async {
      final bat = await productRepo.getProductById('prod_1');
      expect(bat, isNotNull);
      expect(bat!.hasVariants, isTrue);
      expect(bat.variants.length, equals(2));

      final v1 = bat.variants.first;
      expect(v1.attributes['Size'], equals('SH'));
      expect(v1.attributes['Weight'], equals('1160g'));
      expect(v1.stockQuantity, equals(15));
      expect(v1.priceInRupees, equals(2499.0));
      expect(v1.compareAtPriceInRupees, equals(3200.0));
      expect(v1.discountPercentage, equals(22));
    });

    test('product without variants returns empty variants list', () async {
      final shuttles = await productRepo.getProductById('prod_4');
      expect(shuttles, isNotNull);
      expect(shuttles!.hasVariants, isFalse);
    });
  });
}
