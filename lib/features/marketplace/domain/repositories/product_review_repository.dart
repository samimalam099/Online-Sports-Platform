import '../entities/product_review.dart';
import '../entities/seller_review.dart';

abstract class ProductReviewRepository {
  Future<List<ProductReview>> getProductReviews(String productId);
  Future<ProductReview> addProductReview({
    required String productId,
    required String userId,
    required String userName,
    String? orderItemId,
    required double rating,
    required String comment,
  });
  Future<List<SellerReview>> getSellerReviews(String sellerId);
}
