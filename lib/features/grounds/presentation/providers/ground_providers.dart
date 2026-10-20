import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../../sports_places/presentation/providers/sports_place_providers.dart';
import '../../data/datasources/ground_local_data_source.dart';
import '../../data/repositories/ground_booking_repository_impl.dart';
import '../../data/repositories/venue_repository_impl.dart';
import '../../domain/entities/bookable_resource.dart';
import '../../domain/entities/ground_booking.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/slot_reservation.dart';
import '../../domain/entities/sports_venue.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/entities/venue_equipment.dart';
import '../../domain/entities/venue_filter.dart';
import '../../domain/entities/venue_review.dart';
import '../../domain/repositories/ground_booking_repository.dart';
import '../../domain/repositories/venue_repository.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/ground_remote_data_source.dart';

import '../../../auth/presentation/providers/auth_notifier.dart';

enum VenueViewMode { list, map }

// Data Source Provider
final groundRemoteDataSourceProvider = Provider<GroundRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GroundRemoteDataSourceImpl(apiClient);
});

final groundLocalDataSourceProvider = Provider<GroundLocalDataSource>((ref) {
  return GroundLocalDataSource();
});

// Repository Providers
final venueRepositoryProvider = Provider<VenueRepository>((ref) {
  final ds = ref.watch(groundRemoteDataSourceProvider);
  return VenueRepositoryImpl(ds);
});

final groundBookingRepositoryProvider =
    Provider<GroundBookingRepository>((ref) {
  final ds = ref.watch(groundRemoteDataSourceProvider);
  return GroundBookingRepositoryImpl(ds);
});

// Search & Filter Providers
final venueSearchQueryProvider = StateProvider<String>((ref) => '');

final venueFilterProvider =
    StateProvider<VenueFilter>((ref) => const VenueFilter());

final venueSortOptionProvider =
    StateProvider<VenueSortOption>((ref) => VenueSortOption.recommended);

final venueSortOptionsProvider = StateProvider<List<VenueSortOption>>(
    (ref) => const [VenueSortOption.recommended]);

final venueViewModeProvider =
    StateProvider<VenueViewMode>((ref) => VenueViewMode.list);

// Venues List Provider
final venuesListProvider = FutureProvider<List<SportsVenue>>((ref) async {
  final repo = ref.watch(venueRepositoryProvider);
  final filter = ref.watch(venueFilterProvider);
  final sortOption = ref.watch(venueSortOptionProvider);
  final sortOptions = ref.watch(venueSortOptionsProvider);
  final query = ref.watch(venueSearchQueryProvider);
  final locationAsync = ref.watch(locationProvider);
  final selectedRadius = ref.watch(selectedRadiusProvider);

  final updatedFilter = filter.copyWith(
    searchQuery: query,
    maxDistanceKm: selectedRadius,
  );

  final locationData = locationAsync.asData?.value;
  final lat = locationData?.latitude;
  final lng = locationData?.longitude;

  return repo.getVenues(
    filter: updatedFilter,
    sortOption: sortOption,
    sortOptions: sortOptions,
    userLat: lat,
    userLng: lng,
  );
});

// Venue Details Provider
final venueDetailsProvider =
    FutureProvider.family<SportsVenue?, String>((ref, venueId) async {
  final repo = ref.watch(venueRepositoryProvider);
  return repo.getVenueById(venueId);
});

// Bookable Resources Provider
final venueResourcesProvider =
    FutureProvider.family<List<BookableResource>, String>((ref, venueId) async {
  final repo = ref.watch(venueRepositoryProvider);
  return repo.getResourcesForVenue(venueId);
});

// Venue Equipments Provider
final venueEquipmentsProvider =
    FutureProvider.family<List<VenueEquipment>, String>((ref, venueId) async {
  final repo = ref.watch(venueRepositoryProvider);
  return repo.getEquipmentsForVenue(venueId);
});

// Venue Reviews Provider
final venueReviewsProvider =
    FutureProvider.family<List<VenueReview>, String>((ref, venueId) async {
  final repo = ref.watch(venueRepositoryProvider);
  return repo.getVenueReviews(venueId);
});

// Booking Flow State Providers
final selectedResourceProvider =
    StateProvider<BookableResource?>((ref) => null);

final selectedBookingDateProvider = StateProvider<String>((ref) {
  final now = DateTime.now();
  final y = now.year.toString().padLeft(4, '0');
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
});

final selectedBookingDatesProvider = StateProvider<List<String>>((ref) {
  final now = DateTime.now();
  final y = now.year.toString().padLeft(4, '0');
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return ['$y-$m-$d'];
});

// Availability Family Provider
final resourceAvailabilityProvider =
    FutureProvider.family<List<TimeSlot>, ({String resourceId, String date})>(
        (ref, arg) async {
  final repo = ref.watch(venueRepositoryProvider);
  return repo.getAvailability(resourceId: arg.resourceId, date: arg.date);
});

final multiDateResourceAvailabilityProvider = FutureProvider.family<
    List<TimeSlot>,
    ({String resourceId, List<String> dates})>((ref, arg) async {
  final repo = ref.watch(venueRepositoryProvider);
  if (arg.dates.isEmpty) return [];
  if (arg.dates.length == 1) {
    return repo.getAvailability(
        resourceId: arg.resourceId, date: arg.dates.first);
  }

  final results = await Future.wait(
    arg.dates.map(
      (d) => repo.getAvailability(resourceId: arg.resourceId, date: d),
    ),
  );

  final baseSlots = results.first;
  return baseSlots.map((slot) {
    final isBookedOnAnyDate = results.any((slotList) {
      final matching = slotList.firstWhere(
        (s) => s.startTime == slot.startTime,
        orElse: () => slot,
      );
      return matching.status != SlotStatus.available;
    });

    if (isBookedOnAnyDate) {
      return slot.copyWith(status: SlotStatus.booked);
    }
    return slot;
  }).toList();
});

final selectedTimeSlotProvider = StateProvider<TimeSlot?>((ref) => null);

final selectedDateSlotsMapProvider =
    StateProvider<Map<String, List<TimeSlot>>>((ref) => {});

final activeSlotReservationProvider =
    StateProvider<SlotReservation?>((ref) => null);

final selectedEquipmentsProvider =
    StateProvider<List<VenueEquipment>>((ref) => []);

// My Bookings Notifier
class MyGroundBookingsNotifier
    extends StateNotifier<AsyncValue<List<GroundBooking>>> {
  final GroundBookingRepository _repo;
  final String _userId;

  MyGroundBookingsNotifier(this._repo, {required String userId})
      : _userId = userId,
        super(const AsyncValue.loading()) {
    fetchBookings();
  }

  @override
  set state(AsyncValue<List<GroundBooking>> value) {
    if (!mounted) return;
    super.state = value;
  }

  Future<void> fetchBookings() async {
    try {
      if (!mounted) return;
      state = const AsyncValue.loading();
      
      final bookings = await _repo.getMyBookings(_userId);
      if (!mounted) return;
      state = AsyncValue.data(bookings);
    } catch (e, st) {
      if (!mounted) return;
      final errStr = e.toString().toLowerCase();
      if (errStr.contains('401') || errStr.contains('unauthorized')) {
        state = const AsyncValue.data([]);
      } else {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> addBooking(GroundBooking booking) async {
    if (!mounted) return;
    final current = state.value ?? [];
    state = AsyncValue.data([booking, ...current]);
  }

  Future<void> cancelBooking(String bookingId, String reason) async {
    try {
      final cancelled =
          await _repo.cancelBooking(bookingId: bookingId, reason: reason);
      if (!mounted) return;
      final current = state.value ?? [];
      final updated =
          current.map((b) => b.id == bookingId ? cancelled : b).toList();
      state = AsyncValue.data(updated);
    } catch (e, st) {
      if (!mounted) return;
      state = AsyncValue.error(e, st);
    }
  }
}

final myGroundBookingsProvider = StateNotifierProvider<MyGroundBookingsNotifier,
    AsyncValue<List<GroundBooking>>>((ref) {
  final repo = ref.watch(groundBookingRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  return MyGroundBookingsNotifier(repo, userId: user?.id ?? '');
});

final groundBookingDetailProvider =
    FutureProvider.family<GroundBooking?, String>((ref, bookingId) async {
  final bookingsAsync = ref.watch(myGroundBookingsProvider);
  return bookingsAsync.when(
    data: (list) {
      try {
        return list.firstWhere((b) => b.id == bookingId);
      } catch (_) {
        return null;
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// Favorite Venues Notifier
class FavoriteVenuesNotifier extends StateNotifier<Set<String>> {
  FavoriteVenuesNotifier() : super({});

  void toggleFavorite(String venueId) {
    if (state.contains(venueId)) {
      state = {...state}..remove(venueId);
    } else {
      state = {...state, venueId};
    }
  }

  bool isFavorite(String venueId) => state.contains(venueId);
}

final favoriteVenuesProvider =
    StateNotifierProvider<FavoriteVenuesNotifier, Set<String>>((ref) {
  return FavoriteVenuesNotifier();
});


final myGroundsProvider = FutureProvider<List<SportsVenue>>((ref) async {
  final remote = ref.watch(groundRemoteDataSourceProvider);
  return remote.fetchMyGrounds();
});
