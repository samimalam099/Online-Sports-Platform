import 'product.dart';

class WishlistItem {
  final String userId;
  final String productId;
  final Product productSnapshot;
  final DateTime createdAt;

  const WishlistItem({
    required this.userId,
    required this.productId,
    required this.productSnapshot,
    required this.createdAt,
  });
}
