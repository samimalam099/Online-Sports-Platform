import '../entities/bookable_resource.dart';
import '../entities/ground_enums.dart';
import '../entities/sports_venue.dart';
import '../entities/time_slot.dart';
import '../entities/venue_equipment.dart';
import '../entities/venue_filter.dart';
import '../entities/venue_review.dart';

abstract class VenueRepository {
  Future<List<SportsVenue>> getVenues({
    VenueFilter? filter,
    VenueSortOption sortOption = VenueSortOption.recommended,
    List<VenueSortOption> sortOptions = const [],
    double? userLat,
    double? userLng,
  });

  Future<SportsVenue?> getVenueById(String id);

  Future<List<BookableResource>> getResourcesForVenue(String venueId);

  Future<List<TimeSlot>> getAvailability({
    required String resourceId,
    required String date, // YYYY-MM-DD
  });

  Future<List<VenueEquipment>> getEquipmentsForVenue(String venueId);

  Future<List<VenueReview>> getVenueReviews(String venueId);
}
