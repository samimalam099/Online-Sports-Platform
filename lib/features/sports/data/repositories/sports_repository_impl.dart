import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';
import '../../domain/repositories/sports_repository.dart';
import '../datasources/sports_local_data_source.dart';
import '../datasources/sports_remote_data_source.dart';

class SportsRepositoryImpl implements SportsRepository {
  final SportsRemoteDataSource? _remoteDataSource;
  final SportsLocalDataSource _localDataSource;

  SportsRepositoryImpl({
    SportsRemoteDataSource? remoteDataSource,
    SportsLocalDataSource? localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource ?? SportsLocalDataSourceImpl();

  @override
  Future<Result<List<SportEntity>>> getAllSports() async {
    if (_remoteDataSource != null) {
      try {
        final models = await _remoteDataSource.getAllSports();
        if (models.isNotEmpty) {
          return Result.success(models.map((m) => m.toEntity()).toList());
        }
      } catch (_) {
        // Fallback to local data source if remote fails or is offline
      }
    }
    try {
      final models = await _localDataSource.getAllSports();
      return Result.success(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to load sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportEntity>>> getPopularSports() async {
    if (_remoteDataSource != null) {
      try {
        final models = await _remoteDataSource.getPopularSports();
        if (models.isNotEmpty) {
          return Result.success(models.map((m) => m.toEntity()).toList());
        }
      } catch (_) {}
    }
    try {
      final models = await _localDataSource.getPopularSports();
      return Result.success(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to load popular sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportEntity>>> searchSports(String query) async {
    if (_remoteDataSource != null) {
      try {
        final models = await _remoteDataSource.searchSports(query);
        if (models.isNotEmpty) {
          return Result.success(models.map((m) => m.toEntity()).toList());
        }
      } catch (_) {}
    }
    try {
      final models = await _localDataSource.searchSports(query);
      return Result.success(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to search sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportEntity>>> filterSports(SportCategory category) async {
    if (_remoteDataSource != null) {
      try {
        final models = await _remoteDataSource.filterSports(category.value);
        if (models.isNotEmpty) {
          return Result.success(models.map((m) => m.toEntity()).toList());
        }
      } catch (_) {}
    }
    try {
      final models = await _localDataSource.filterSports(category.value);
      return Result.success(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to filter sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<SportEntity?>> getSportById(String id) async {
    if (_remoteDataSource != null) {
      try {
        final model = await _remoteDataSource.getSportById(id);
        if (model != null) {
          return Result.success(model.toEntity());
        }
      } catch (_) {}
    }
    try {
      final model = await _localDataSource.getSportById(id);
      return Result.success(model?.toEntity());
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to find sport: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportEntity>>> getRecommendedSports({
    List<String>? userPreferredSports,
  }) async {
    try {
      final allResult = await getAllSports();
      final Result<List<SportEntity>> res = allResult.fold<Result<List<SportEntity>>>(
        onSuccess: (entities) {
          if (userPreferredSports != null && userPreferredSports.isNotEmpty) {
            final prefsLower =
                userPreferredSports.map((p) => p.toLowerCase()).toSet();
            final matched = entities
                .where((s) => prefsLower.contains(s.name.toLowerCase()))
                .toList();
            final remaining = entities
                .where((s) => !prefsLower.contains(s.name.toLowerCase()))
                .toList();
            return Result.success([...matched, ...remaining]);
          }
          return Result.success(entities.where((s) => s.isPopular).toList());
        },
        onFailure: (failure) => Result.failure(failure),
      );
      return res;
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to load recommendations: ${e.toString()}'));
    }
  }
}

