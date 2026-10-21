import '../../../../core/utils/distance_calculator.dart';
import '../../domain/entities/bookable_resource.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/sports_venue.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/entities/venue_equipment.dart';
import '../../domain/entities/venue_filter.dart';
import '../../domain/entities/venue_review.dart';
import '../../domain/repositories/venue_repository.dart';
import '../datasources/ground_local_data_source.dart';
import '../datasources/ground_remote_data_source.dart';

class VenueRepositoryImpl implements VenueRepository {
  final GroundRemoteDataSource? _remoteDataSource;
  final GroundLocalDataSource? _localDataSource;

  VenueRepositoryImpl([dynamic dataSource])
      : _remoteDataSource = dataSource is GroundRemoteDataSource ? dataSource : null,
        _localDataSource = dataSource is GroundLocalDataSource ? dataSource : null;

  @override
  Future<List<SportsVenue>> getVenues({
    VenueFilter? filter,
    VenueSortOption sortOption = VenueSortOption.recommended,
    List<VenueSortOption> sortOptions = const [],
    double? userLat,
    double? userLng,
  }) async {
    List<SportsVenue> list;
    if (_remoteDataSource != null) {
      final activeSport = filter?.selectedSportIds.isNotEmpty == true &&
              filter!.selectedSportIds.first != 'all'
          ? filter.selectedSportIds.first
          : null;
      list = await _remoteDataSource.getVenues(
        city: filter?.city,
        search: filter?.searchQuery,
        sport: activeSport,
      );
    } else {
      list = await _localDataSource!.getVenues();
    }

    if (filter != null) {
      // 1. Search Query (Case-insensitive matching across name, description, facilityType, city, address, sports)
      if (filter.searchQuery.trim().isNotEmpty) {
        final query = filter.searchQuery.trim().toLowerCase();
        list = list.where((v) {
          final matchesName = v.name.toLowerCase().contains(query);
          final matchesDesc = v.description.toLowerCase().contains(query);
          final matchesType = v.facilityType.toLowerCase().contains(query);
          final matchesCity = v.city.toLowerCase().contains(query);
          final matchesAddress = v.address.toLowerCase().contains(query);
          final matchesSport =
              v.sports.any((s) => s.toLowerCase().contains(query));
          return matchesName ||
              matchesDesc ||
              matchesType ||
              matchesCity ||
              matchesAddress ||
              matchesSport;
        }).toList();
      }

      // 2. City Filter
      if (filter.city != null && filter.city!.isNotEmpty) {
        final targetCity = filter.city!.toLowerCase();
        list = list.where((v) => v.city.toLowerCase() == targetCity).toList();
      }

      // 3. Sport & Ground Type Filter (Supports Multi-Choice)
      if (filter.selectedSportIds.isNotEmpty) {
        final targetSports = filter.selectedSportIds
            .where((s) => s != 'all')
            .map((s) => s.toLowerCase())
            .toList();
        if (targetSports.isNotEmpty) {
          list = list.where((v) {
            final facilityLower = v.facilityType.toLowerCase();
            final nameLower = v.name.toLowerCase();
            return targetSports.any((ts) {
              if (ts == 'kho-kho' || ts == 'khokho') {
                return facilityLower.contains('kho') ||
                    nameLower.contains('kho') ||
                    v.sports.any((s) => s.toLowerCase().contains('kho'));
              }
              if (ts == 'kabaddi') {
                return facilityLower.contains('kabaddi') ||
                    nameLower.contains('kabaddi') ||
                    v.sports.any((s) => s.toLowerCase().contains('kabaddi'));
              }
              if (ts == 'tennis-cricket') {
                return facilityLower.contains('tennis cricket') ||
                    nameLower.contains('tennis cricket');
              }
              if (ts == 'leather-pitch' || ts == 'leather-cricket') {
                return facilityLower.contains('leather') ||
                    nameLower.contains('leather') ||
                    facilityLower.contains('stadium');
              }
              if (ts == 'box-cricket') {
                return facilityLower.contains('box') ||
                    nameLower.contains('box') ||
                    v.sports.any((s) => s.toLowerCase().contains('box'));
              }
              if (ts == 'tennis') {
                return (facilityLower.contains('tennis') && !facilityLower.contains('tennis cricket')) ||
                    (nameLower.contains('tennis') && !nameLower.contains('tennis cricket')) ||
                    v.sports.any((s) => s.toLowerCase() == 'tennis');
              }
              final normalized = ts.replaceAll('-', ' ').replaceAll('_', ' ');
              final matchesSport = v.sports.any((s) {
                final sLower = s.toLowerCase();
                return sLower == ts ||
                    sLower == normalized ||
                    sLower.contains(ts) ||
                    sLower.contains(normalized) ||
                    ts.contains(sLower) ||
                    normalized.contains(sLower);
              });
              return matchesSport ||
                  facilityLower.contains(ts) ||
                  facilityLower.contains(normalized) ||
                  nameLower.contains(ts) ||
                  nameLower.contains(normalized);
            });
          }).toList();
        }
      } else if (filter.sportId != null &&
          filter.sportId!.isNotEmpty &&
          filter.sportId != 'all') {
        final targetSport = filter.sportId!.toLowerCase();
        final normalizedTarget = targetSport.replaceAll('-', ' ').replaceAll('_', ' ');
        list = list.where((v) {
          final facilityLower = v.facilityType.toLowerCase();
          final nameLower = v.name.toLowerCase();
          if (targetSport == 'kho-kho' || targetSport == 'khokho') {
            return facilityLower.contains('kho') ||
                nameLower.contains('kho') ||
                v.sports.any((s) => s.toLowerCase().contains('kho'));
          }
          if (targetSport == 'kabaddi') {
            return facilityLower.contains('kabaddi') ||
                nameLower.contains('kabaddi') ||
                v.sports.any((s) => s.toLowerCase().contains('kabaddi'));
          }
          if (targetSport == 'tennis-cricket') {
            return facilityLower.contains('tennis cricket') ||
                nameLower.contains('tennis cricket');
          }
          if (targetSport == 'leather-pitch' || targetSport == 'leather-cricket') {
            return facilityLower.contains('leather') || nameLower.contains('leather');
          }
          if (targetSport == 'box-cricket') {
            return facilityLower.contains('box') ||
                nameLower.contains('box') ||
                v.sports.any((s) => s.toLowerCase().contains('box'));
          }
          if (targetSport == 'tennis') {
            return (facilityLower.contains('tennis') && !facilityLower.contains('tennis cricket')) ||
                (nameLower.contains('tennis') && !nameLower.contains('tennis cricket')) ||
                v.sports.any((s) => s.toLowerCase() == 'tennis');
          }
          return v.sports.any((s) {
                final sLower = s.toLowerCase();
                return sLower == targetSport ||
                    sLower == normalizedTarget ||
                    sLower.contains(targetSport) ||
                    sLower.contains(normalizedTarget);
              }) ||
              facilityLower.contains(targetSport) ||
              facilityLower.contains(normalizedTarget) ||
              nameLower.contains(targetSport) ||
              nameLower.contains(normalizedTarget);
        }).toList();
      }

      // 4. Indoor / Outdoor Filter
      if (filter.indoorOutdoor != null) {
        list = list.where((v) {
          if (filter.indoorOutdoor == IndoorOutdoorType.both) return true;
          return v.indoorOutdoor == filter.indoorOutdoor ||
              v.indoorOutdoor == IndoorOutdoorType.both;
        }).toList();
      }

      // 5. Facility Type Filter
      if (filter.facilityType != null && filter.facilityType!.isNotEmpty) {
        final targetType = filter.facilityType!.toLowerCase();
        list = list
            .where((v) => v.facilityType.toLowerCase() == targetType)
            .toList();
      }

      // 6. Only Verified Filter
      if (filter.onlyVerified) {
        list = list.where((v) => v.isVerified).toList();
      }

      // 7. Only Available Filter
      if (filter.onlyAvailable) {
        list = list.where((v) => v.isAvailable).toList();
      }

      // 8. Price Range Filter
      if (filter.minPrice != null) {
        final minPaise = (filter.minPrice! * 100).round();
        list = list.where((v) => v.startingPriceInPaise >= minPaise).toList();
      }
      if (filter.maxPrice != null) {
        final maxPaise = (filter.maxPrice! * 100).round();
        list = list.where((v) => v.startingPriceInPaise <= maxPaise).toList();
      }

      // 9. Facilities Filter
      if (filter.selectedFacilities.isNotEmpty) {
        list = list.where((v) {
          return filter.selectedFacilities
              .every((fac) => v.facilities.contains(fac));
        }).toList();
      }

      // 10. Distance Filter
      // Only apply distance constraint when user is not actively searching by text and radius is finite (< 100km)
      if (userLat != null &&
          userLng != null &&
          filter.searchQuery.trim().isEmpty &&
          filter.maxDistanceKm < 100 &&
          !filter.maxDistanceKm.isInfinite) {
        final filteredByDist = list.where((v) {
          final dist = DistanceCalculator.calculateDistanceInKm(
            userLat,
            userLng,
            v.latitude,
            v.longitude,
          );
          return dist <= filter.maxDistanceKm;
        }).toList();

        if (filteredByDist.isNotEmpty) {
          list = filteredByDist;
        }
      }
    }

    // Multi-Choice Sorting Engine
    final activeSortOptions =
        (sortOptions.isNotEmpty) ? sortOptions : [sortOption];

    if (activeSortOptions.length == 1) {
      final single = activeSortOptions.first;
      switch (single) {
        case VenueSortOption.recommended:
          list.sort((a, b) {
            final cmp = b.rating.compareTo(a.rating);
            if (cmp != 0 || userLat == null || userLng == null) return cmp;
            final distA = DistanceCalculator.calculateDistanceInKm(
                userLat, userLng, a.latitude, a.longitude);
            final distB = DistanceCalculator.calculateDistanceInKm(
                userLat, userLng, b.latitude, b.longitude);
            return distA.compareTo(distB);
          });
          break;
        case VenueSortOption.highestRated:
          list.sort((a, b) => b.rating.compareTo(a.rating));
          break;
        case VenueSortOption.lowestPrice:
          list.sort((a, b) =>
              a.startingPriceInPaise.compareTo(b.startingPriceInPaise));
          break;
        case VenueSortOption.highestPrice:
          list.sort((a, b) =>
              b.startingPriceInPaise.compareTo(a.startingPriceInPaise));
          break;
        case VenueSortOption.nearest:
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
        case VenueSortOption.mostAvailable:
          list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
          break;
      }
    } else {
      // Multi-Attribute Score Engine (e.g. Nearest + Highest Rated)
      final maxDist = (filter?.maxDistanceKm ?? 50.0).clamp(1.0, 100.0);

      double computeCompositeScore(SportsVenue v) {
        double score = 0.0;
        int count = 0;

        for (final opt in activeSortOptions) {
          switch (opt) {
            case VenueSortOption.highestRated:
            case VenueSortOption.recommended:
              score += (v.rating / 5.0) * 100.0;
              count++;
              break;

            case VenueSortOption.nearest:
              if (userLat != null && userLng != null) {
                final dist = DistanceCalculator.calculateDistanceInKm(
                  userLat,
                  userLng,
                  v.latitude,
                  v.longitude,
                );
                final distNorm = (1.0 - (dist / maxDist)).clamp(0.0, 1.0);
                score += distNorm * 100.0;
                count++;
              } else {
                score += 50.0;
                count++;
              }
              break;

            case VenueSortOption.lowestPrice:
              final priceRupees = v.startingPriceInPaise / 100.0;
              final priceNorm = (1.0 - (priceRupees / 2000.0)).clamp(0.0, 1.0);
              score += priceNorm * 100.0;
              count++;
              break;

            case VenueSortOption.highestPrice:
              final priceRupees = v.startingPriceInPaise / 100.0;
              final priceNorm = (priceRupees / 2000.0).clamp(0.0, 1.0);
              score += priceNorm * 100.0;
              count++;
              break;

            case VenueSortOption.mostAvailable:
              if (v.isAvailable) score += 50.0;
              count++;
              break;
          }
        }

        return count > 0 ? (score / count) : score;
      }

      list.sort((a, b) =>
          computeCompositeScore(b).compareTo(computeCompositeScore(a)));
    }

    return list;
  }

  @override
  Future<SportsVenue?> getVenueById(String id) {
    if (_remoteDataSource != null) return _remoteDataSource.getVenueById(id);
    return _localDataSource!.getVenueById(id);
  }

  @override
  Future<List<BookableResource>> getResourcesForVenue(String venueId) {
    if (_remoteDataSource != null) return _remoteDataSource.getResourcesForVenue(venueId);
    return _localDataSource!.getResourcesForVenue(venueId);
  }

  @override
  Future<List<TimeSlot>> getAvailability({
    required String resourceId,
    required String date,
  }) {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getAvailability(resourceId: resourceId, date: date);
    }
    return _localDataSource!.getAvailability(resourceId: resourceId, date: date);
  }

  @override
  Future<List<VenueEquipment>> getEquipmentsForVenue(String venueId) {
    if (_remoteDataSource != null) return _remoteDataSource.getEquipmentsForVenue(venueId);
    return _localDataSource!.getEquipmentsForVenue(venueId);
  }

  @override
  Future<List<VenueReview>> getVenueReviews(String venueId) {
    if (_remoteDataSource != null) return _remoteDataSource.getVenueReviews(venueId);
    return _localDataSource!.getVenueReviews(venueId);
  }
}
