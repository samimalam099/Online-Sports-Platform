import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/product_review_repository_impl.dart';

void main() {
  group('Product & Seller Reviews Tests', () {
    late ProductReviewRepositoryImpl reviewRepo;

    setUp(() {
      final dataSource = MarketplaceLocalDataSource();
      reviewRepo = ProductReviewRepositoryImpl(dataSource);
    });

    test('getProductReviews returns reviews for specific product', () async {
      final reviews = await reviewRepo.getProductReviews('prod_1');
      expect(reviews.isNotEmpty, isTrue);
      expect(reviews.first.comment, contains('pickup'));
      expect(reviews.first.isVerifiedPurchase, isTrue);
    });

    test('addProductReview creates review with verified purchase flag',
        () async {
      final review = await reviewRepo.addProductReview(
        productId: 'prod_2',
        userId: 'usr_buyer_1',
        userName: 'Vikram',
        orderItemId: 'item_101',
        rating: 5.0,
        comment: 'Super fast delivery and authentic shoes!',
      );

      expect(review.productId, equals('prod_2'));
      expect(review.isVerifiedPurchase, isTrue);
      expect(review.rating, equals(5.0));
    });
  });
}
