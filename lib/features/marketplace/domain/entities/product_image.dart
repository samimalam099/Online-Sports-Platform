class ProductImage {
  final String id;
  final String productId;
  final String url;
  final int sortOrder;
  final String? altText;

  const ProductImage({
    required this.id,
    required this.productId,
    required this.url,
    required this.sortOrder,
    this.altText,
  });
}
