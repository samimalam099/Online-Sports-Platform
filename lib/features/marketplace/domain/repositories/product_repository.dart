import '../entities/product.dart';
import '../entities/product_filter.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({ProductFilter? filter});
  Future<Product?> getProductById(String id);
  Future<List<Product>> searchProducts(String query);
  Future<List<Product>> getFeaturedProducts();
  Future<List<Product>> getPopularProducts();
  Future<List<Product>> getNewArrivals();
  Future<List<Product>> getDiscountedOffers();
  Future<List<Product>> getProductsBySeller(String sellerId);
}
