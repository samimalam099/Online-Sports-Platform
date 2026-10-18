import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/venue_local_data_source.dart';
import '../../data/repositories/mock_maps_service.dart';
import '../../domain/entities/booking_hold.dart';
import '../../domain/entities/ground_enums.dart' show IndoorOutdoorType;
import '../../domain/entities/venue_analytics.dart';
import '../../domain/entities/venue_facility.dart';
import '../../domain/entities/venue_owner_profile.dart';
import '../../domain/entities/venue_profile.dart';
import '../../domain/entities/venue_review.dart';
import '../../domain/entities/venue_slot.dart';
import '../../domain/services/maps_service.dart';
import 'ground_providers.dart';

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
  final query = ref.watch(venueSearchQueryProvider);
  final sport = ref.watch(venueSportFilterProvider);
  final env = ref.watch(venueEnvironmentFilterProvider);
  final city = ref.watch(venueCityFilterProvider);
  final state = ref.watch(venueStateFilterProvider);

  try {
    final remoteDS = ref.watch(groundRemoteDataSourceProvider);
    final remoteGrounds = await remoteDS.getVenues(
      city: city,
      search: query,
    );
    if (remoteGrounds.isNotEmpty) {
      return remoteGrounds.map((v) {
        VenueEnvironment vEnv = VenueEnvironment.outdoor;
        if (v.indoorOutdoor == IndoorOutdoorType.indoor) {
          vEnv = VenueEnvironment.indoor;
        } else if (v.indoorOutdoor == IndoorOutdoorType.both) {
          vEnv = VenueEnvironment.both;
        }
        return VenueProfile(
          venueId: v.id,
          name: v.name,
          description: v.description,
          type: VenueType.ground,
          environment: vEnv,
          sports: v.sports,
          address: v.address,
          city: v.city,
          state: v.state,
          latitude: v.latitude,
          longitude: v.longitude,
          images: v.gallery,
          verificationStatus: v.verificationStatus,
          rating: v.rating,
          reviewCount: v.reviewCount,
          ownerId: v.ownerId ?? '',
        );
      }).toList();
    }
  } catch (_) {}

  final dataSource = ref.watch(venueDataSourceProvider);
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
  try {
    final remoteDS = ref.watch(groundRemoteDataSourceProvider);
    final remoteGrounds = await remoteDS.getVenues();
    if (remoteGrounds.isNotEmpty) {
      return remoteGrounds.map((v) => VenueProfile(
        venueId: v.id,
        name: v.name,
        description: v.description,
        type: VenueType.ground,
        environment: v.indoorOutdoor == IndoorOutdoorType.indoor
            ? VenueEnvironment.indoor
            : (v.indoorOutdoor == IndoorOutdoorType.both ? VenueEnvironment.both : VenueEnvironment.outdoor),
        sports: v.sports,
        address: v.address,
        city: v.city,
        state: v.state,
        latitude: v.latitude,
        longitude: v.longitude,
        images: v.gallery,
        verificationStatus: v.verificationStatus,
        rating: v.rating,
        reviewCount: v.reviewCount,
        ownerId: v.ownerId ?? '',
      )).toList();
    }
  } catch (_) {}
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getNearbyVenues(
    latitude: coords['lat'] ?? 26.8920,
    longitude: coords['lng'] ?? 75.8050,
  );
});

final venueDetailsProvider =
    FutureProvider.family<VenueProfile?, String>((ref, venueId) async {
  try {
    final remoteDS = ref.watch(groundRemoteDataSourceProvider);
    final v = await remoteDS.getVenueById(venueId);
    if (v != null) {
      return VenueProfile(
        venueId: v.id,
        name: v.name,
        description: v.description,
        type: VenueType.ground,
        environment: v.indoorOutdoor == IndoorOutdoorType.indoor
            ? VenueEnvironment.indoor
            : (v.indoorOutdoor == IndoorOutdoorType.both ? VenueEnvironment.both : VenueEnvironment.outdoor),
        sports: v.sports,
        address: v.address,
        city: v.city,
        state: v.state,
        latitude: v.latitude,
        longitude: v.longitude,
        images: v.gallery,
        verificationStatus: v.verificationStatus,
        rating: v.rating,
        reviewCount: v.reviewCount,
        ownerId: v.ownerId ?? '',
      );
    }
  } catch (_) {}
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueDetails(venueId);
});

final venueFacilitiesProvider =
    FutureProvider.family<List<VenueFacility>, String>((ref, venueId) async {
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueFacilities(venueId);
});

final venueSelectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

class VenueSlotsController extends StateNotifier<AsyncValue<List<VenueSlot>>> {
  final VenueLocalDataSource _dataSource;
  final String _venueId;
  final DateTime _date;

  VenueSlotsController(this._dataSource, this._venueId, this._date)
      : super(const AsyncValue.loading()) {
    loadSlots();
  }

  Future<void> loadSlots() async {
    try {
      state = const AsyncValue.loading();
      final slots = await _dataSource.getVenueSlots(_venueId, _date);
      state = AsyncValue.data(slots);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleBlockSlot(String slotId, {String? reason}) async {
    final slots = state.value ?? [];
    final current = slots.firstWhere((s) => s.id == slotId);
    final targetStatus = current.status == SlotStatus.blocked
        ? SlotStatus.available
        : SlotStatus.blocked;
    await _dataSource.updateSlotStatus(
      slotId: slotId,
      status: targetStatus,
      notes: targetStatus == SlotStatus.blocked
          ? (reason ?? 'Blocked for maintenance')
          : null,
      bookedByName:
          targetStatus == SlotStatus.available ? null : current.bookedByName,
      bookedByPhone:
          targetStatus == SlotStatus.available ? null : current.bookedByPhone,
    );
    await loadSlots();
  }

  Future<void> bookWalkInSlot({
    required String slotId,
    required String customerName,
    String? customerPhone,
    String? notes,
  }) async {
    await _dataSource.updateSlotStatus(
      slotId: slotId,
      status: SlotStatus.blocked,
      bookedByName: customerName,
      bookedByPhone: customerPhone,
      notes: notes ?? 'Walk-In Cash Booking',
    );
    await loadSlots();
  }

  Future<void> checkInPlayer(String slotId) async {
    await _dataSource.updateSlotStatus(
      slotId: slotId,
      status: SlotStatus.booked,
      isCheckedIn: true,
    );
    await loadSlots();
  }
}

final venueSlotsControllerProvider = StateNotifierProvider.family<
    VenueSlotsController, AsyncValue<List<VenueSlot>>, String>((ref, venueId) {
  final ds = ref.watch(venueDataSourceProvider);
  final date = ref.watch(venueSelectedDateProvider);
  return VenueSlotsController(ds, venueId, date);
});

final venueSlotsProvider =
    FutureProvider.family<List<VenueSlot>, String>((ref, venueId) async {
  final date = ref.watch(venueSelectedDateProvider);
  final dataSource = ref.watch(venueDataSourceProvider);
  return dataSource.getVenueSlots(venueId, date);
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
