import '../entities/product.dart';
import '../entities/product_filter.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({ProductFilter? filter});
  Future<Product?> getProductById(String id);
  Future<List<Product>> searchProducts(String query);
  Future<List<Product>> getFeaturedProducts({ProductFilter? filter});
  Future<List<Product>> getPopularProducts({ProductFilter? filter});
  Future<List<Product>> getNewArrivals({ProductFilter? filter});
  Future<List<Product>> getDiscountedOffers({ProductFilter? filter});
  Future<List<Product>> getProductsBySeller(String sellerId);
}
