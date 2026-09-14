import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/sport_category.dart';
import '../../domain/entities/sport_entity.dart';
import '../../domain/repositories/sports_repository.dart';
import '../datasources/sports_local_data_source.dart';
import '../datasources/sports_remote_data_source.dart';

class SportsRepositoryImpl implements SportsRepository {
  final SportsRemoteDataSource? _remoteDataSource;
  final SportsLocalDataSource? _localDataSource;

  SportsRepositoryImpl({
    SportsRemoteDataSource? remoteDataSource,
    SportsLocalDataSource? localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<Result<List<SportEntity>>> getAllSports() async {
    try {
      if (_remoteDataSource != null) {
        final models = await _remoteDataSource.getAllSports();
        return Result.success(models.map((m) => m.toEntity()).toList());
      }
      final models = await _localDataSource!.getAllSports();
      return Result.success(models.map((m) => m.toEntity()).toList());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to load sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportEntity>>> getPopularSports() async {
    try {
      if (_remoteDataSource != null) {
        final models = await _remoteDataSource.getPopularSports();
        return Result.success(models.map((m) => m.toEntity()).toList());
      }
      final models = await _localDataSource!.getPopularSports();
      return Result.success(models.map((m) => m.toEntity()).toList());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to load popular sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportEntity>>> searchSports(String query) async {
    try {
      if (_remoteDataSource != null) {
        final models = await _remoteDataSource.searchSports(query);
        return Result.success(models.map((m) => m.toEntity()).toList());
      }
      final models = await _localDataSource!.searchSports(query);
      return Result.success(models.map((m) => m.toEntity()).toList());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to search sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportEntity>>> filterSports(SportCategory category) async {
    try {
      if (_remoteDataSource != null) {
        final models = await _remoteDataSource.filterSports(category.value);
        return Result.success(models.map((m) => m.toEntity()).toList());
      }
      final models = await _localDataSource!.filterSports(category.value);
      return Result.success(models.map((m) => m.toEntity()).toList());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(
          UIErrorFailure(message: 'Failed to filter sports: ${e.toString()}'));
    }
  }

  @override
  Future<Result<SportEntity?>> getSportById(String id) async {
    try {
      if (_remoteDataSource != null) {
        final model = await _remoteDataSource.getSportById(id);
        return Result.success(model?.toEntity());
      }
      final model = await _localDataSource!.getSportById(id);
      return Result.success(model?.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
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
      return allResult.fold(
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
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to load recommendations: ${e.toString()}'));
    }
  }
}

