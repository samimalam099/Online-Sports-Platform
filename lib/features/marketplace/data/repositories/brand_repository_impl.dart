import '../../domain/entities/brand.dart';
import '../../domain/repositories/brand_repository.dart';
import '../datasources/marketplace_local_data_source.dart';

class BrandRepositoryImpl implements BrandRepository {
  final MarketplaceLocalDataSource _dataSource;

  BrandRepositoryImpl(this._dataSource);

  @override
  Future<List<Brand>> getBrands() async {
    return _dataSource.getBrands();
  }

  @override
  Future<Brand?> getBrandById(String id) async {
    return _dataSource.getBrandById(id);
  }
}
