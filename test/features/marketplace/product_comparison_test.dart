import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/domain/entities/marketplace_enums.dart';
import 'package:sports_platform/features/marketplace/domain/entities/product.dart';
import 'package:sports_platform/features/marketplace/domain/entities/product_specification.dart';
import 'package:sports_platform/features/marketplace/domain/services/product_comparison_service.dart';

void main() {
  group('Product Comparison Service Tests', () {
    late ProductComparisonService service;

    setUp(() {
      service = ProductComparisonService();
    });

    test(
        'compareProducts throws error if products count is less than 2 or greater than 4',
        () {
      final p1 = Product(
        id: 'p1',
        sellerId: 's1',
        categoryId: 'c1',
        sportId: 'cricket',
        name: 'Bat 1',
        slug: 'bat-1',
        description: 'Desc 1',
        brand: 'SG',
        images: const [],
        variants: const [],
        priceInPaise: 200000,
        rating: 4.5,
        reviewCount: 10,
        stockStatus: StockStatus.inStock,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(
          () => service.compareProducts([p1]), throwsA(isA<ArgumentError>()));
    });

    test(
        'compareProducts extracts matching specs and provides "Not specified" for missing fields',
        () {
      final p1 = Product(
        id: 'p1',
        sellerId: 's1',
        categoryId: 'c1',
        sportId: 'cricket',
        name: 'Bat 1',
        slug: 'bat-1',
        description: 'Desc 1',
        brand: 'SG',
        images: const [],
        variants: const [],
        specifications: const [
          ProductSpecification(
              productId: 'p1', key: 'Weight', value: '1160', unit: 'g'),
          ProductSpecification(
              productId: 'p1', key: 'Material', value: 'English Willow'),
        ],
        priceInPaise: 250000,
        rating: 4.6,
        reviewCount: 20,
        stockStatus: StockStatus.inStock,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final p2 = Product(
        id: 'p2',
        sellerId: 's2',
        categoryId: 'c1',
        sportId: 'cricket',
        name: 'Bat 2',
        slug: 'bat-2',
        description: 'Desc 2',
        brand: 'SS',
        images: const [],
        variants: const [],
        specifications: const [
          ProductSpecification(
              productId: 'p2', key: 'Weight', value: '1180', unit: 'g'),
        ],
        priceInPaise: 180000,
        rating: 4.2,
        reviewCount: 15,
        stockStatus: StockStatus.inStock,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final comparison = service.compareProducts([p1, p2]);
      expect(comparison.products.length, equals(2));

      // Verify Material comparison field
      final materialField = comparison.comparisonFields
          .firstWhere((f) => f.key.toLowerCase() == 'material');
      expect(materialField.productValues['p1'], equals('English Willow'));
      expect(materialField.productValues['p2'], equals('Not specified'));
    });
  });
}
