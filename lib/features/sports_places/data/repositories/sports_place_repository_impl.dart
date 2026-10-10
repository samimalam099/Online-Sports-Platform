import '../datasources/google_places_remote_data_source.dart';
import '../../../grounds/data/datasources/ground_remote_data_source.dart';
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
  final GroundRemoteDataSource? _remoteDataSource;
  final GooglePlacesRemoteDataSource? _googlePlacesRemoteDataSource;

  SportsPlaceRepositoryImpl({
    required SportsPlaceLocalDataSource localDataSource,
    GroundRemoteDataSource? remoteDataSource,
    GooglePlacesRemoteDataSource? googlePlacesRemoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _googlePlacesRemoteDataSource = googlePlacesRemoteDataSource;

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
      final allPlaces = <SportsPlace>[];

      for (final model in models) {
        allPlaces.add(model.toEntity());
      }

      if (_remoteDataSource != null) {
        try {
          final venues = await _remoteDataSource.getVenues();
          for (final v in venues) {
            allPlaces.add(
              SportsPlace(
                id: v.id,
                name: v.name,
                address: v.address,
                city: v.city,
                state: v.state,
                latitude: v.latitude,
                longitude: v.longitude,
                rating: v.rating,
                reviewCount: v.reviewCount,
                type: PlaceType.ground,
                sports: v.sports,
                isVerified: v.isVerified,
              ),
            );
          }
        } catch (_) {}
      }

      if (_googlePlacesRemoteDataSource != null) {
        try {
          final discovered = await _googlePlacesRemoteDataSource.getNearbyPlaces(
            latitude: latitude,
            longitude: longitude,
            radiusKm: radiusKm,
            sport: sport,
            keyword: searchQuery,
          );
          for (final d in discovered) {
            if (!allPlaces.any((p) => p.id == d.placeId || p.name.toLowerCase() == d.name.toLowerCase())) {
              allPlaces.add(
                SportsPlace(
                  id: d.placeId,
                  name: d.name,
                  address: d.address,
                  city: d.city ?? 'Local Area',
                  state: d.state ?? 'State',
                  latitude: d.latitude,
                  longitude: d.longitude,
                  rating: d.rating ?? 4.5,
                  reviewCount: d.ratingCount ?? 12,
                  type: d.category.toLowerCase().contains('acad') ? PlaceType.academy : PlaceType.ground,
                  sports: d.supportedSports,
                  isVerified: d.isPlayxeraVerified,
                  distanceInKm: d.distanceKm,
                ),
              );
            }
          }
        } catch (_) {}
      }

      final results = <SportsPlace>[];
      final normSport = sport?.trim().toLowerCase();
      final normQuery = searchQuery?.trim().toLowerCase();

      for (final place in allPlaces) {
        final dist = DistanceCalculator.calculateDistanceInKm(
          latitude,
          longitude,
          place.latitude,
          place.longitude,
        );

        // Distance Radius filter
        if (dist > radiusKm) continue;

        // Facility Type filter
        if (placeType != null && placeType != PlaceType.all) {
          if (place.type != placeType) continue;
        }

        // Sport filter
        if (normSport != null && normSport.isNotEmpty && normSport != 'all') {
          final hasSport =
              place.sports.any((s) => s.toLowerCase() == normSport);
          if (!hasSport) continue;
        }

        // Search Query filter
        if (normQuery != null && normQuery.isNotEmpty) {
          final matchesName = place.name.toLowerCase().contains(normQuery);
          final matchesAddress =
              place.address.toLowerCase().contains(normQuery);
          final matchesSport =
              place.sports.any((s) => s.toLowerCase().contains(normQuery));
          if (!matchesName && !matchesAddress && !matchesSport) continue;
        }

        results.add(place.copyWith(distanceInKm: dist));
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
