import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/product_repository_impl.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';
import 'package:sports_platform/features/marketplace/domain/entities/product_filter.dart';

void main() {
  group('ProductRepository Search, Filter & Sort Tests', () {
    late ProductRepositoryImpl productRepo;
    late MarketplaceLocalDataSource dataSource;

    setUp(() {
      dataSource = MarketplaceLocalDataSource();
      productRepo = ProductRepositoryImpl(dataSource);
    });

    test('getProducts returns all active demo products when filter is empty',
        () async {
      final products = await productRepo.getProducts();
      expect(products.isNotEmpty, isTrue);
      expect(products.any((p) => p.name.contains('Cricket Bat')), isTrue);
      expect(products.any((p) => p.name.contains('Football')), isTrue);
      expect(products.any((p) => p.name.contains('Tennis')), isTrue);
    });

    test('filter by sport returns sport-specific products', () async {
      final cricketProds = await productRepo.getProducts(
        filter: const ProductFilter(sportId: 'cricket'),
      );
      expect(cricketProds.every((p) => p.sportId == 'cricket'), isTrue);

      final footballProds = await productRepo.getProducts(
        filter: const ProductFilter(sportId: 'football'),
      );
      expect(footballProds.every((p) => p.sportId == 'football'), isTrue);
    });

    test('searchProducts finds products matching name or brand', () async {
      final results = await productRepo.searchProducts('cricket bat');
      expect(results.isNotEmpty, isTrue);
      expect(results.first.name, contains('Cricket Bat'));
    });

    test('sort products by price low to high', () async {
      final sorted = await productRepo.getProducts(
        filter:
            const ProductFilter(sortOption: ProductSortOption.priceLowToHigh),
      );
      for (int i = 0; i < sorted.length - 1; i++) {
        expect(sorted[i].priceInPaise <= sorted[i + 1].priceInPaise, isTrue);
      }
    });

    test('sort products by price high to low', () async {
      final sorted = await productRepo.getProducts(
        filter:
            const ProductFilter(sortOption: ProductSortOption.priceHighToLow),
      );
      for (int i = 0; i < sorted.length - 1; i++) {
        expect(sorted[i].priceInPaise >= sorted[i + 1].priceInPaise, isTrue);
      }
    });
  });
}
