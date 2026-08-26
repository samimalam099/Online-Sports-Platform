import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/place_type.dart';
import '../../domain/entities/sports_place.dart';
import '../../domain/repositories/sports_place_repository.dart';
import '../datasources/sports_place_local_data_source.dart';

class SportsPlaceRepositoryImpl implements SportsPlaceRepository {
  final SportsPlaceLocalDataSource _localDataSource;

  SportsPlaceRepositoryImpl(
      {required SportsPlaceLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Result<List<SportsPlace>>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    double radiusKm = 10,
    String? sport,
    PlaceType? placeType,
    String? searchQuery,
  }) async {
    try {
      final models = await _localDataSource.getAllPlaces();

      final results = <SportsPlace>[];
      final normSport = sport?.trim().toLowerCase();
      final normQuery = searchQuery?.trim().toLowerCase();

      for (final model in models) {
        final dist = DistanceCalculator.calculateDistanceInKm(
          latitude,
          longitude,
          model.latitude,
          model.longitude,
        );

        // Distance Radius filter
        if (dist > radiusKm) continue;

        // Facility Type filter
        if (placeType != null && placeType != PlaceType.all) {
          if (PlaceTypeX.fromString(model.type) != placeType) continue;
        }

        // Sport filter
        if (normSport != null && normSport.isNotEmpty && normSport != 'all') {
          final hasSport =
              model.sports.any((s) => s.toLowerCase() == normSport);
          if (!hasSport) continue;
        }

        // Search Query filter
        if (normQuery != null && normQuery.isNotEmpty) {
          final matchesName = model.name.toLowerCase().contains(normQuery);
          final matchesAddress =
              model.address.toLowerCase().contains(normQuery);
          final matchesSport =
              model.sports.any((s) => s.toLowerCase().contains(normQuery));
          if (!matchesName && !matchesAddress && !matchesSport) continue;
        }

        results.add(model.toEntity(calculatedDistance: dist));
      }

      // Sort by distance ascending
      results
          .sort((a, b) => (a.distanceInKm ?? 0).compareTo(b.distanceInKm ?? 0));

      return Result.success(results);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch nearby places: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<SportsPlace>>> searchPlaces(String query) async {
    return getNearbyPlaces(
      latitude: 26.9124,
      longitude: 75.7873,
      radiusKm: 50,
      searchQuery: query,
    );
  }

  @override
  Future<Result<SportsPlace?>> getPlaceById(String id) async {
    try {
      final model = await _localDataSource.getPlaceById(id);
      return Result.success(model?.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch place details: ${e.toString()}'));
    }
  }
}
