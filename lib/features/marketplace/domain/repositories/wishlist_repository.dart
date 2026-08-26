import '../entities/wishlist_item.dart';

abstract class WishlistRepository {
  Future<List<WishlistItem>> getWishlist(String userId);
  Future<List<WishlistItem>> addToWishlist({
    required String userId,
    required String productId,
  });
  Future<List<WishlistItem>> removeFromWishlist({
    required String userId,
    required String productId,
  });
  Future<bool> isInWishlist({
    required String userId,
    required String productId,
  });
}
