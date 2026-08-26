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

class VenueRepositoryImpl implements VenueRepository {
  final GroundLocalDataSource _dataSource;

  VenueRepositoryImpl(this._dataSource);

  @override
  Future<List<SportsVenue>> getVenues({
    VenueFilter? filter,
    VenueSortOption sortOption = VenueSortOption.recommended,
    double? userLat,
    double? userLng,
  }) async {
    List<SportsVenue> list = await _dataSource.getVenues();

    if (filter != null) {
      // 1. Search Query (Case-insensitive matching across name, description, facilityType, city, address, sports)
      if (filter.searchQuery.trim().isNotEmpty) {
        final query = filter.searchQuery.trim().toLowerCase();
        list = list.where((v) {
          final matchName = v.name.toLowerCase().contains(query);
          final matchDesc = v.description.toLowerCase().contains(query);
          final matchType = v.facilityType.toLowerCase().contains(query);
          final matchCity = v.city.toLowerCase().contains(query);
          final matchAddr = v.address.toLowerCase().contains(query);
          final matchSports =
              v.sports.any((s) => s.toLowerCase().contains(query));
          return matchName ||
              matchDesc ||
              matchType ||
              matchCity ||
              matchAddr ||
              matchSports;
        }).toList();
      }

      // 2. City Filter
      if (filter.city != null && filter.city!.isNotEmpty) {
        final targetCity = filter.city!.toLowerCase();
        list = list.where((v) => v.city.toLowerCase() == targetCity).toList();
      }

      // 3. Sport Filter
      if (filter.sportId != null &&
          filter.sportId!.isNotEmpty &&
          filter.sportId != 'all') {
        final targetSport = filter.sportId!.toLowerCase();
        list = list
            .where((v) => v.sports.any((s) => s.toLowerCase() == targetSport))
            .toList();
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
        list = list
            .where((v) =>
                v.facilityType.toLowerCase() ==
                filter.facilityType!.toLowerCase())
            .toList();
      }

      // 6. Only Verified Filter
      if (filter.onlyVerified) {
        list = list.where((v) => v.isVerified).toList();
      }

      // 7. Rating Filter
      if (filter.minRating != null) {
        list = list.where((v) => v.rating >= filter.minRating!).toList();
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
      if (userLat != null && userLng != null) {
        list = list.where((v) {
          final dist = DistanceCalculator.calculateDistanceInKm(
            userLat,
            userLng,
            v.latitude,
            v.longitude,
          );
          return dist <= filter.maxDistanceKm;
        }).toList();
      }
    }

    // Sorting
    switch (sortOption) {
      case VenueSortOption.recommended:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case VenueSortOption.highestRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case VenueSortOption.lowestPrice:
        list.sort(
            (a, b) => a.startingPriceInPaise.compareTo(b.startingPriceInPaise));
        break;
      case VenueSortOption.highestPrice:
        list.sort(
            (a, b) => b.startingPriceInPaise.compareTo(a.startingPriceInPaise));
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

    return list;
  }

  @override
  Future<SportsVenue?> getVenueById(String id) => _dataSource.getVenueById(id);

  @override
  Future<List<BookableResource>> getResourcesForVenue(String venueId) =>
      _dataSource.getResourcesForVenue(venueId);

  @override
  Future<List<TimeSlot>> getAvailability({
    required String resourceId,
    required String date,
  }) =>
      _dataSource.getAvailability(resourceId: resourceId, date: date);

  @override
  Future<List<VenueEquipment>> getEquipmentsForVenue(String venueId) =>
      _dataSource.getEquipmentsForVenue(venueId);

  @override
  Future<List<VenueReview>> getVenueReviews(String venueId) =>
      _dataSource.getVenueReviews(venueId);
}
