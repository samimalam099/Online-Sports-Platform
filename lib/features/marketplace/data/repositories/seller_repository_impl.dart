import '../../domain/entities/marketplace_seller.dart';
import '../../domain/repositories/seller_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class SellerRepositoryImpl implements SellerRepository {
  final MarketplaceLocalDataSource _dataSource;

  SellerRepositoryImpl(this._dataSource);

  @override
  Future<MarketplaceSeller?> getSellerById(String id) async {
    final sellers = await _dataSource.getSellers();
    try {
      return sellers.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<MarketplaceSeller>> getVerifiedSellers() async {
    final sellers = await _dataSource.getSellers();
    return sellers.where((s) => s.isVerified).toList();
  }
}
