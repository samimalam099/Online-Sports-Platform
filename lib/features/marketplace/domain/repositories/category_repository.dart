import '../entities/marketplace_category.dart';

abstract class CategoryRepository {
  Future<List<MarketplaceCategory>> getCategories();
  Future<MarketplaceCategory?> getCategoryById(String id);
}
