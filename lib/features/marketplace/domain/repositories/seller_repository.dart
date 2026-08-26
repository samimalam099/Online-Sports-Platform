import '../entities/marketplace_seller.dart';

abstract class SellerRepository {
  Future<MarketplaceSeller?> getSellerById(String id);
  Future<List<MarketplaceSeller>> getVerifiedSellers();
}
