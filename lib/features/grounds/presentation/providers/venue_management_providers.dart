import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/venue_local_data_source.dart';
import '../../data/repositories/mock_maps_service.dart';
import '../../domain/entities/booking_hold.dart';
import '../../domain/entities/venue_analytics.dart';
import '../../domain/entities/venue_facility.dart';
import '../../domain/entities/venue_owner_profile.dart';
import '../../domain/entities/venue_profile.dart';
import '../../domain/entities/venue_review.dart';
import '../../domain/entities/venue_slot.dart';
import '../../domain/services/maps_service.dart';

final mapsServiceProvider = Provider<MapsService>((ref) {
  return MockMapsService();
});

final venueDataSourceProvider = Provider<VenueLocalDataSource>((ref) {
  return VenueLocalDataSource();
});

final venueSearchQueryProvider = StateProvider<String>((ref) => '');
final venueSportFilterProvider = StateProvider<String?>((ref) => null);
final venueEnvironmentFilterProvider =
    StateProvider<VenueEnvironment?>((ref) => null);
final venueCityFilterProvider = StateProvider<String?>((ref) => null);
final venueStateFilterProvider = StateProvider<String?>((ref) => null);

final searchedVenuesProvider = FutureProvider<List<VenueProfile>>((ref) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  final query = ref.watch(venueSearchQueryProvider);
  final sport = ref.watch(venueSportFilterProvider);
  final env = ref.watch(venueEnvironmentFilterProvider);
  final city = ref.watch(venueCityFilterProvider);
  final state = ref.watch(venueStateFilterProvider);

  return dataSource.searchVenues(
    query: query,
    sport: sport,
    environment: env,
    city: city,
    state: state,
  );
});

final nearbyVenuesProvider =
    FutureProvider.family<List<VenueProfile>, Map<String, double>>(
        (ref, coords) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getNearbyVenues(
    latitude: coords['lat'] ?? 26.8920,
    longitude: coords['lng'] ?? 75.8050,
  );
});

final venueDetailsProvider =
    FutureProvider.family<VenueProfile?, String>((ref, venueId) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueDetails(venueId);
});

final venueFacilitiesProvider =
    FutureProvider.family<List<VenueFacility>, String>((ref, venueId) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueFacilities(venueId);
});

final venueSlotsProvider =
    FutureProvider.family<List<VenueSlot>, String>((ref, venueId) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueSlots(
      venueId, DateTime.now().add(const Duration(days: 1)));
});

final venueReviewsListProvider =
    FutureProvider.family<List<VenueReview>, String>((ref, venueId) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueReviews(venueId);
});

final venueOwnerProfileProvider =
    FutureProvider.family<VenueOwnerProfile, String>((ref, ownerId) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueOwnerProfile(ownerId);
});

final venueAnalyticsMetricsProvider =
    FutureProvider.family<VenueAnalytics, String>((ref, venueId) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueAnalytics(venueId);
});

final activeVenueHoldProvider = StateProvider<BookingHold?>((ref) => null);
