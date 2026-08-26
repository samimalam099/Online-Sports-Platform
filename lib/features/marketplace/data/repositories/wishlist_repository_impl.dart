import '../../domain/entities/wishlist_item.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  final MarketplaceLocalDataSource _dataSource;

  WishlistRepositoryImpl(this._dataSource);

  @override
  Future<List<WishlistItem>> getWishlist(String userId) {
    return _dataSource.getWishlist(userId);
  }

  @override
  Future<List<WishlistItem>> addToWishlist({
    required String userId,
    required String productId,
  }) {
    return _dataSource.addToWishlist(userId: userId, productId: productId);
  }

  @override
  Future<List<WishlistItem>> removeFromWishlist({
    required String userId,
    required String productId,
  }) {
    return _dataSource.removeFromWishlist(userId: userId, productId: productId);
  }

  @override
  Future<bool> isInWishlist({
    required String userId,
    required String productId,
  }) async {
    final list = await _dataSource.getWishlist(userId);
    return list.any((w) => w.productId == productId);
  }
}
