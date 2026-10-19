import '../../domain/entities/product.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/marketplace_local_data_source.dart';
import '../datasources/marketplace_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final MarketplaceRemoteDataSource? _remoteDataSource;
  final MarketplaceLocalDataSource _localDataSource;

  ProductRepositoryImpl(this._localDataSource, [this._remoteDataSource]);

  @override
  Future<List<Product>> getProducts({ProductFilter? filter}) async {
    if (_remoteDataSource != null) {
      try {
        final remoteProducts = await _remoteDataSource.getProducts(
          filter: filter,
        );
        if (remoteProducts.isNotEmpty) return remoteProducts;
      } catch (_) {}
    }
    return _localDataSource.getProducts(filter: filter);
  }

  @override
  Future<Product?> getProductById(String id) async {
    if (_remoteDataSource != null) {
      try {
        final remote = await _remoteDataSource.getProductById(id);
        if (remote != null) return remote;
      } catch (_) {}
    }
    final all = await getProducts();
    try {
      return all.firstWhere((p) => p.id == id);
    } catch (_) {
      return _localDataSource.getProductById(id);
    }
  }

  @override
  Future<List<Product>> searchProducts(String query) {
    return getProducts(filter: ProductFilter(searchQuery: query));
  }

  @override
  Future<List<Product>> getFeaturedProducts({ProductFilter? filter}) async {
    final all = await getProducts(filter: filter);
    return all.where((p) => p.rating >= 4.7).toList();
  }

  @override
  Future<List<Product>> getPopularProducts({ProductFilter? filter}) async {
    final all = await getProducts(filter: filter);
    final list = List<Product>.from(all);
    list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    return list;
  }

  @override
  Future<List<Product>> getNewArrivals({ProductFilter? filter}) async {
    final all = await getProducts(filter: filter);
    final list = List<Product>.from(all);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<Product>> getDiscountedOffers({ProductFilter? filter}) async {
    final all = await getProducts(filter: filter);
    return all.where((p) => p.discountPercentage != null).toList();
  }

  @override
  Future<List<Product>> getProductsBySeller(String sellerId) async {
    final all = await getProducts();
    return all.where((p) => p.sellerId == sellerId).toList();
  }
}
