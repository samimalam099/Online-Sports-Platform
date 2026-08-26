import '../../domain/entities/marketplace_category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final MarketplaceLocalDataSource _dataSource;

  CategoryRepositoryImpl(this._dataSource);

  @override
  Future<List<MarketplaceCategory>> getCategories() {
    return _dataSource.getCategories();
  }

  @override
  Future<MarketplaceCategory?> getCategoryById(String id) async {
    final list = await _dataSource.getCategories();
    try {
      return list.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
