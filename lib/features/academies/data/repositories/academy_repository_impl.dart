import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_entity.dart';
import '../../domain/entities/academy_sort_option.dart';
import '../../domain/repositories/academy_repository.dart';
import '../datasources/academy_local_data_source.dart';

class AcademyRepositoryImpl implements AcademyRepository {
  final AcademyLocalDataSource _localDataSource;

  AcademyRepositoryImpl({required AcademyLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Result<List<AcademyEntity>>> getAcademies({
    double? userLat,
    double? userLng,
    double radiusKm = 50,
    String? sport,
    String? searchQuery,
    bool? verifiedOnly,
    double? minRating,
    String? priceRange,
    AcademySortOption sortOption = AcademySortOption.recommended,
  }) async {
    try {
      final models = await _localDataSource.getAllAcademies();
      final lat = userLat ?? 26.9124;
      final lng = userLng ?? 75.7873;

      final results = <AcademyEntity>[];
      final normSport = sport?.trim().toLowerCase();
      final normQuery = searchQuery?.trim().toLowerCase();

      for (final model in models) {
        final dist = DistanceCalculator.calculateDistanceInKm(
          lat,
          lng,
          model.latitude,
          model.longitude,
        );

        // Distance radius filter
        if (dist > radiusKm) continue;

        // Verified filter
        if (verifiedOnly == true && !model.isVerified) continue;

        // Min rating filter
        if (minRating != null && model.rating < minRating) continue;

        // Sport filter
        if (normSport != null && normSport.isNotEmpty && normSport != 'all') {
          final hasSport =
              model.sports.any((s) => s.toLowerCase() == normSport);
          if (!hasSport) continue;
        }

        // Search query filter (Name, City, Area, Sport)
        if (normQuery != null && normQuery.isNotEmpty) {
          final matchesName = model.name.toLowerCase().contains(normQuery);
          final matchesCity = model.city.toLowerCase().contains(normQuery);
          final matchesAddress =
              model.address.toLowerCase().contains(normQuery);
          final matchesSport =
              model.sports.any((s) => s.toLowerCase().contains(normQuery));
          if (!matchesName &&
              !matchesCity &&
              !matchesAddress &&
              !matchesSport) {
            continue;
          }
        }

        // Price range filter
        if (priceRange != null &&
            priceRange.isNotEmpty &&
            priceRange != 'all') {
          if (priceRange == 'under1000' && model.startingPrice >= 1000) {
            continue;
          }
          if (priceRange == '1000_2500' &&
              (model.startingPrice < 1000 || model.startingPrice > 2500)) {
            continue;
          }
          if (priceRange == '2500_5000' &&
              (model.startingPrice < 2500 || model.startingPrice > 5000)) {
            continue;
          }
          if (priceRange == 'above5000' && model.startingPrice <= 5000) {
            continue;
          }
        }

        results.add(model.toEntity(calculatedDistance: dist));
      }

      // Apply Sorting
      results.sort((a, b) {
        switch (sortOption) {
          case AcademySortOption.recommended:
            return (b.rating * b.reviewCount)
                .compareTo(a.rating * a.reviewCount);
          case AcademySortOption.nearest:
            return (a.distanceInKm ?? 0).compareTo(b.distanceInKm ?? 0);
          case AcademySortOption.highestRated:
            return b.rating.compareTo(a.rating);
          case AcademySortOption.lowestPrice:
            return a.startingPrice.compareTo(b.startingPrice);
          case AcademySortOption.highestPrice:
            return b.startingPrice.compareTo(a.startingPrice);
          case AcademySortOption.mostPopular:
            return b.reviewCount.compareTo(a.reviewCount);
        }
      });

      return Result.success(results);
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch academies: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<AcademyEntity>>> searchAcademies(String query) async {
    return getAcademies(searchQuery: query);
  }

  @override
  Future<Result<AcademyEntity?>> getAcademyById(String id) async {
    try {
      final model = await _localDataSource.getAcademyById(id);
      return Result.success(model?.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch academy details: ${e.toString()}'));
    }
  }
}
