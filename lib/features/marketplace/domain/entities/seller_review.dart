class SellerReview {
  final String id;
  final String sellerId;
  final String userId;
  final String userName;
  final String orderId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const SellerReview({
    required this.id,
    required this.sellerId,
    required this.userId,
    required this.userName,
    required this.orderId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}
