class ProductVariant {
  final String id;
  final String productId;
  final String sku;
  final String name; // e.g. "Size: SH, Weight: 1160g" or "Size 8"
  final Map<String, String>
      attributes; // e.g. {"Size": "SH", "Weight": "1160g"}
  final int priceInPaise;
  final int? compareAtPriceInPaise;
  final int stockQuantity;
  final bool isAvailable;

  const ProductVariant({
    required this.id,
    required this.productId,
    required this.sku,
    required this.name,
    required this.attributes,
    required this.priceInPaise,
    this.compareAtPriceInPaise,
    required this.stockQuantity,
    required this.isAvailable,
  });

  double get priceInRupees => priceInPaise / 100.0;
  double? get compareAtPriceInRupees =>
      compareAtPriceInPaise != null ? compareAtPriceInPaise! / 100.0 : null;

  int? get discountPercentage {
    if (compareAtPriceInPaise == null ||
        compareAtPriceInPaise! <= priceInPaise) {
      return null;
    }
    final diff = compareAtPriceInPaise! - priceInPaise;
    return ((diff / compareAtPriceInPaise!) * 100).round();
  }
}
