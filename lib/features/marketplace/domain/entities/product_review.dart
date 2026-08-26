class ProductReview {
  final String id;
  final String productId;
  final String userId;
  final String userName;
  final String? orderItemId;
  final double rating;
  final String comment;
  final bool isVerifiedPurchase;
  final DateTime createdAt;

  const ProductReview({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    this.orderItemId,
    required this.rating,
    required this.comment,
    required this.isVerifiedPurchase,
    required this.createdAt,
  });
}
