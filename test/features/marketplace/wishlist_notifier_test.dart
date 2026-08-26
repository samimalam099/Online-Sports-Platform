import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/data/datasources/marketplace_local_data_source.dart';
import 'package:sports_platform/features/marketplace/data/repositories/wishlist_repository_impl.dart';

void main() {
  group('WishlistRepository Tests', () {
    late WishlistRepositoryImpl wishlistRepo;

    setUp(() {
      final dataSource = MarketplaceLocalDataSource();
      wishlistRepo = WishlistRepositoryImpl(dataSource);
    });

    test('addToWishlist and removeFromWishlist manage saved items', () async {
      final list1 = await wishlistRepo.addToWishlist(
        userId: 'usr_1',
        productId: 'prod_1',
      );
      expect(list1.length, equals(1));
      expect(list1.first.productId, equals('prod_1'));

      final isFav = await wishlistRepo.isInWishlist(
        userId: 'usr_1',
        productId: 'prod_1',
      );
      expect(isFav, isTrue);

      final list2 = await wishlistRepo.removeFromWishlist(
        userId: 'usr_1',
        productId: 'prod_1',
      );
      expect(list2.isEmpty, isTrue);
    });
  });
}
