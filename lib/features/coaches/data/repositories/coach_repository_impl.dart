import '../../../../core/utils/distance_calculator.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_filter.dart';
import '../../domain/entities/coach_report.dart';
import '../../domain/entities/coach_review.dart';
import '../../domain/repositories/coach_repository.dart';
import '../datasources/coach_local_data_source.dart';
import '../datasources/coach_remote_data_source.dart';

class CoachRepositoryImpl implements CoachRepository {
  final CoachRemoteDataSource? _remoteDataSource;
  final CoachLocalDataSource? _localDataSource;

  CoachRepositoryImpl([dynamic dataSource])
      : _remoteDataSource = dataSource is CoachRemoteDataSource ? dataSource : null,
        _localDataSource = dataSource is CoachLocalDataSource ? dataSource : null;

  @override
  Future<List<Coach>> getCoaches({
    CoachFilter? filter,
    CoachSortOption sortOption = CoachSortOption.recommended,
    double? userLat,
    double? userLng,
  }) async {
    List<Coach> list;
    if (_remoteDataSource != null) {
      list = await _remoteDataSource.getCoaches(
        city: filter?.city,
        search: filter?.searchQuery,
        sportId: filter?.sportId,
      );
    } else {
      list = List<Coach>.from(_localDataSource!.getCoaches());
    }

    if (filter != null) {
      // 1. Search Query (Case-insensitive matching across name, sports, specializations, city)
      if (filter.searchQuery != null && filter.searchQuery!.trim().isNotEmpty) {
        final query = filter.searchQuery!.trim().toLowerCase();
        list = list.where((c) {
          final matchesName = c.name.toLowerCase().contains(query);
          final matchesSport =
              c.sports.any((s) => s.toLowerCase().contains(query));
          final matchesSpec =
              c.specializations.any((sp) => sp.toLowerCase().contains(query));
          final matchesCity = c.city.toLowerCase().contains(query);
          return matchesName || matchesSport || matchesSpec || matchesCity;
        }).toList();
      }

      // 2. Sport Filter
      if (filter.sportId != null && filter.sportId!.isNotEmpty) {
        final targetSport = filter.sportId!.toLowerCase();
        list = list
            .where((c) => c.sports.any((s) => s.toLowerCase() == targetSport))
            .toList();
      }

      // 3. Minimum Experience Years
      if (filter.minExperienceYears != null) {
        list = list
            .where((c) => c.experienceYears >= filter.minExperienceYears!)
            .toList();
      }

      // 4. Verified Only
      if (filter.onlyVerified) {
        list = list.where((c) => c.isVerified).toList();
      }

      // 5. Minimum Rating
      if (filter.minRating != null) {
        list = list.where((c) => c.rating >= filter.minRating!).toList();
      }

      // 6. Price Range
      if (filter.minPrice != null) {
        final minPaise = (filter.minPrice! * 100).toInt();
        list = list.where((c) => c.startingPriceInPaise >= minPaise).toList();
      }
      if (filter.maxPrice != null) {
        final maxPaise = (filter.maxPrice! * 100).toInt();
        list = list.where((c) => c.startingPriceInPaise <= maxPaise).toList();
      }

      // 7. Coaching Types
      if (filter.selectedCoachingTypes.isNotEmpty) {
        list = list.where((c) {
          return filter.selectedCoachingTypes
              .any((type) => c.coachingTypes.contains(type));
        }).toList();
      }

      // 8. Distance Radius Filter
      if (filter.maxDistanceKm != null && userLat != null && userLng != null) {
        list = list.where((c) {
          final dist = DistanceCalculator.calculateDistanceInKm(
            userLat,
            userLng,
            c.latitude,
            c.longitude,
          );
          return dist <= filter.maxDistanceKm!;
        }).toList();
      }
    }

    // Sorting
    switch (sortOption) {
      case CoachSortOption.recommended:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case CoachSortOption.highestRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case CoachSortOption.mostExperienced:
        list.sort((a, b) => b.experienceYears.compareTo(a.experienceYears));
        break;
      case CoachSortOption.lowestPrice:
        list.sort(
            (a, b) => a.startingPriceInPaise.compareTo(b.startingPriceInPaise));
        break;
      case CoachSortOption.highestPrice:
        list.sort(
            (a, b) => b.startingPriceInPaise.compareTo(a.startingPriceInPaise));
        break;
      case CoachSortOption.nearest:
        if (userLat != null && userLng != null) {
          list.sort((a, b) {
            final distA = DistanceCalculator.calculateDistanceInKm(
              userLat,
              userLng,
              a.latitude,
              a.longitude,
            );
            final distB = DistanceCalculator.calculateDistanceInKm(
              userLat,
              userLng,
              b.latitude,
              b.longitude,
            );
            return distA.compareTo(distB);
          });
        }
        break;
      case CoachSortOption.mostAvailable:
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
    }

    return list;
  }

  @override
  Future<Coach?> getCoachById(String id) async {
    if (_remoteDataSource != null) return _remoteDataSource.getCoachById(id);
    return _localDataSource!.getCoachById(id);
  }

  @override
  Future<List<CoachReview>> getCoachReviews(String coachId) async {
    if (_remoteDataSource != null) return _remoteDataSource.getCoachReviews(coachId);
    return _localDataSource!.getCoachReviews(coachId);
  }

  @override
  Future<bool> reportCoach({
    required String coachId,
    required String userId,
    required ReportCategory category,
    required String description,
  }) async {
    final report = CoachReport(
      id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
      coachId: coachId,
      userId: userId,
      category: category,
      description: description,
      createdAt: DateTime.now(),
    );
    final local = _localDataSource;
    if (local != null) {
      return local.reportCoach(report);
    }
    return true;
  }
}
