import '../../domain/entities/product.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final MarketplaceLocalDataSource _dataSource;

  ProductRepositoryImpl(this._dataSource);

  @override
  Future<List<Product>> getProducts({ProductFilter? filter}) {
    return _dataSource.getProducts(filter: filter);
  }

  @override
  Future<Product?> getProductById(String id) {
    return _dataSource.getProductById(id);
  }

  @override
  Future<List<Product>> searchProducts(String query) {
    return _dataSource.getProducts(filter: ProductFilter(searchQuery: query));
  }

  @override
  Future<List<Product>> getFeaturedProducts() async {
    final all = await _dataSource.getProducts();
    return all.where((p) => p.rating >= 4.7).toList();
  }

  @override
  Future<List<Product>> getPopularProducts() async {
    final all = await _dataSource.getProducts();
    all.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    return all;
  }

  @override
  Future<List<Product>> getNewArrivals() async {
    final all = await _dataSource.getProducts();
    all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return all;
  }

  @override
  Future<List<Product>> getDiscountedOffers() async {
    final all = await _dataSource.getProducts();
    return all.where((p) => p.discountPercentage != null).toList();
  }

  @override
  Future<List<Product>> getProductsBySeller(String sellerId) async {
    final all = await _dataSource.getProducts();
    return all.where((p) => p.sellerId == sellerId).toList();
  }
}
