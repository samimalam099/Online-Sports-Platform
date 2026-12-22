import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_entity.dart';
import '../../domain/entities/academy_sort_option.dart';
import '../../domain/repositories/academy_repository.dart';
import '../datasources/academy_local_data_source.dart';
import '../datasources/academy_remote_data_source.dart';
import '../models/academy_model.dart';

class AcademyRepositoryImpl implements AcademyRepository {
  final AcademyRemoteDataSource? _remoteDataSource;
  final AcademyLocalDataSource _localDataSource;
  List<AcademyModel> _cachedModels = const [];

  AcademyRepositoryImpl({
    AcademyRemoteDataSource? remoteDataSource,
    AcademyLocalDataSource? localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource ?? AcademyLocalDataSourceImpl();

  @override
  Future<Result<List<AcademyEntity>>> getAcademies({
    double? userLat,
    double? userLng,
    double radiusKm = 50,
    String? sport,
    List<String>? sports,
    String? searchQuery,
    bool? verifiedOnly,
    double? minRating,
    String? priceRange,
    AcademySortOption? sortOption,
    Set<AcademySortOption> sortOptions = const {AcademySortOption.recommended},
  }) async {
    final effectiveSortOptions =
        sortOption != null ? {sortOption} : sortOptions;
    try {
      List<AcademyModel> models;
      if (_remoteDataSource != null) {
        try {
          // Fetch full list once and filter locally so sport/name/city/area
          // searches never drop matches due to backend OR mismatch.
          models = await _remoteDataSource.getAllAcademies(sportId: sport);
          if (models.isNotEmpty) {
            _cachedModels = models;
          } else if (_cachedModels.isNotEmpty) {
            models = _cachedModels;
          }
        } catch (_) {
          models = _cachedModels.isNotEmpty
              ? _cachedModels
              : await _localDataSource.getAllAcademies();
        }
      } else {
        models = await _localDataSource.getAllAcademies();
      }
      final lat = userLat ?? 26.9124;
      final lng = userLng ?? 75.7873;

      final results = <AcademyEntity>[];
      final normSport = sport?.trim().toLowerCase();
      final targetSports = (sports ?? [])
          .where((s) => s.isNotEmpty && s.toLowerCase() != 'all')
          .map((s) => s.toLowerCase())
          .toList();
      final normQuery = searchQuery?.trim().toLowerCase();

      for (final model in models) {
        final dist = DistanceCalculator.calculateDistanceInKm(
          lat,
          lng,
          model.latitude,
          model.longitude,
        );

        // Distance radius filter (only filter if explicit radiusKm constraint < 100 is specified and matching item exists)
        if (radiusKm < 100 && model.latitude != 0.0 && model.longitude != 0.0 && dist > radiusKm) {
          final hasNearby = models.any((m) =>
              m.latitude != 0.0 &&
              m.longitude != 0.0 &&
              DistanceCalculator.calculateDistanceInKm(lat, lng, m.latitude, m.longitude) <= radiusKm);
          if (hasNearby) continue;
        }

        // Verified filter
        if (verifiedOnly == true && !model.isVerified) continue;

        // Min rating filter
        if (minRating != null && model.rating < minRating) continue;

        // Multi-Sport filter (normalize hyphens/spaces so kho-kho == kho kho)
        String normSportKey(String v) =>
            v.toLowerCase().replaceAll(RegExp(r'[\s\-_]+'), '');
        if (targetSports.isNotEmpty) {
          final normTargets = targetSports.map(normSportKey).toSet();
          final hasMatchingSport = model.sports.any((s) {
            final ns = normSportKey(s);
            return normTargets.any((t) => ns == t || ns.contains(t) || t.contains(ns));
          });
          if (!hasMatchingSport) continue;
        } else if (normSport != null &&
            normSport.isNotEmpty &&
            normSport != 'all') {
          final nsTarget = normSportKey(normSport);
          final hasSport = model.sports.any((s) {
            final ns = normSportKey(s);
            return ns == nsTarget || ns.contains(nsTarget) || nsTarget.contains(ns);
          });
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

      // Apply Multi-Choice Composite Sorting
      if (effectiveSortOptions.isEmpty) {
        results.sort((a, b) =>
            (b.rating * b.reviewCount).compareTo(a.rating * a.reviewCount));
      } else if (effectiveSortOptions.length == 1) {
        final single = effectiveSortOptions.first;
        results.sort((a, b) => _compareBySingleOption(a, b, single));
      } else {
        results.sort((a, b) {
          final scoreA = _computeCompositeScore(a, effectiveSortOptions);
          final scoreB = _computeCompositeScore(b, effectiveSortOptions);
          return scoreB.compareTo(scoreA);
        });
      }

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
      AcademyModel? model;
      if (_remoteDataSource != null) {
        try {
          model = await _remoteDataSource.getAcademyById(id);
        } catch (_) {
          model = await _localDataSource.getAcademyById(id);
        }
      } else {
        model = await _localDataSource.getAcademyById(id);
      }
      return Result.success(model?.toEntity());
    } on AppException catch (e) {
      return Result.failure(Failure.fromException(e));
    } catch (e) {
      return Result.failure(UIErrorFailure(
          message: 'Failed to fetch academy details: ${e.toString()}'));
    }
  }

  int _compareBySingleOption(
      AcademyEntity a, AcademyEntity b, AcademySortOption option) {
    switch (option) {
      case AcademySortOption.recommended:
        return (b.rating * b.reviewCount).compareTo(a.rating * a.reviewCount);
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
  }

  double _computeCompositeScore(
      AcademyEntity academy, Set<AcademySortOption> options) {
    double totalScore = 0.0;

    for (final opt in options) {
      switch (opt) {
        case AcademySortOption.recommended:
          totalScore += (academy.rating / 5.0) * 0.4 +
              ((academy.isVerified ? 1 : 0) * 0.3);
          break;
        case AcademySortOption.nearest:
          final dist = academy.distanceInKm ?? 10.0;
          totalScore += (1.0 / (1.0 + dist)) * 1.5;
          break;
        case AcademySortOption.highestRated:
          totalScore += (academy.rating / 5.0) * 1.2;
          break;
        case AcademySortOption.lowestPrice:
          totalScore += (1.0 / (1.0 + academy.startingPrice / 500.0)) * 1.0;
          break;
        case AcademySortOption.highestPrice:
          totalScore += (academy.startingPrice / 5000.0) * 1.0;
          break;
        case AcademySortOption.mostPopular:
          totalScore += (academy.reviewCount / 200.0).clamp(0.0, 1.0) * 1.0;
          break;
      }
    }

    return totalScore;
  }
}
