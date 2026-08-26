import 'product.dart';

class ComparisonField {
  final String key;
  final String label;
  final Map<String, String>
      productValues; // productId -> display string or "Not specified"

  const ComparisonField({
    required this.key,
    required this.label,
    required this.productValues,
  });
}

class ProductComparison {
  final List<Product> products;
  final List<ComparisonField> comparisonFields;

  const ProductComparison({
    required this.products,
    required this.comparisonFields,
  });
}
