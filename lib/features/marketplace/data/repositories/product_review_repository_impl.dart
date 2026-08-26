import '../../domain/entities/product_review.dart';
import '../../domain/entities/seller_review.dart';
import '../../domain/repositories/product_review_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class ProductReviewRepositoryImpl implements ProductReviewRepository {
  final MarketplaceLocalDataSource _dataSource;

  ProductReviewRepositoryImpl(this._dataSource);

  @override
  Future<List<ProductReview>> getProductReviews(String productId) {
    return _dataSource.getProductReviews(productId);
  }

  @override
  Future<ProductReview> addProductReview({
    required String productId,
    required String userId,
    required String userName,
    String? orderItemId,
    required double rating,
    required String comment,
  }) async {
    final review = ProductReview(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      productId: productId,
      userId: userId,
      userName: userName,
      orderItemId: orderItemId,
      rating: rating,
      comment: comment,
      isVerifiedPurchase: orderItemId != null,
      createdAt: DateTime.now(),
    );

    return _dataSource.addProductReview(review);
  }

  @override
  Future<List<SellerReview>> getSellerReviews(String sellerId) {
    return _dataSource.getSellerReviews(sellerId);
  }
}
