import '../entities/product.dart';
import '../entities/product_comparison.dart';
import '../entities/product_specification.dart';

class ProductComparisonService {
  ProductComparison compareProducts(List<Product> products) {
    if (products.length < 2 || products.length > 4) {
      throw ArgumentError(
          'Product comparison requires between 2 and 4 products.');
    }

    final fields = <ComparisonField>[];

    // 1. Price
    final priceMap = <String, String>{};
    for (final p in products) {
      priceMap[p.id] = '₹${p.priceInRupees.toStringAsFixed(0)}';
    }
    fields.add(
        ComparisonField(key: 'price', label: 'Price', productValues: priceMap));

    // 2. Rating
    final ratingMap = <String, String>{};
    for (final p in products) {
      ratingMap[p.id] = '${p.rating} / 5.0 (${p.reviewCount} reviews)';
    }
    fields.add(ComparisonField(
        key: 'rating', label: 'Rating', productValues: ratingMap));

    // 3. Brand
    final brandMap = <String, String>{};
    for (final p in products) {
      brandMap[p.id] = p.brand.isNotEmpty ? p.brand : 'Not specified';
    }
    fields.add(
        ComparisonField(key: 'brand', label: 'Brand', productValues: brandMap));

    // 4. Availability
    final stockMap = <String, String>{};
    for (final p in products) {
      stockMap[p.id] = p.stockStatus.name;
    }
    fields.add(ComparisonField(
        key: 'availability', label: 'Availability', productValues: stockMap));

    // 5. Gather all unique specification keys across all products
    final allSpecKeys = <String>{};
    for (final p in products) {
      for (final spec in p.specifications) {
        allSpecKeys.add(spec.key);
      }
    }

    for (final key in allSpecKeys) {
      final specMap = <String, String>{};
      for (final p in products) {
        final match = p.specifications.firstWhere(
          (s) => s.key.toLowerCase() == key.toLowerCase(),
          orElse: () => ProductSpecification(
              productId: p.id, key: key, value: 'Not specified'),
        );
        specMap[p.id] =
            match.value.isNotEmpty ? match.formattedValue : 'Not specified';
      }
      fields.add(ComparisonField(key: key, label: key, productValues: specMap));
    }

    return ProductComparison(products: products, comparisonFields: fields);
  }
}
