import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../data/datasources/coach_local_data_source.dart';
import '../../data/repositories/coach_booking_repository_impl.dart';
import '../../data/repositories/coach_repository_impl.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_filter.dart';
import '../../domain/entities/coach_review.dart';
import '../../domain/entities/coach_slot_reservation.dart';
import '../../domain/repositories/coach_booking_repository.dart';
import '../../domain/repositories/coach_repository.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/coach_remote_data_source.dart';

import '../../../auth/presentation/providers/auth_notifier.dart';

// Data Source Provider
final coachRemoteDataSourceProvider = Provider<CoachRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return CoachRemoteDataSourceImpl(apiClient);
});

final coachLocalDataSourceProvider = Provider<CoachLocalDataSource>((ref) {
  return CoachLocalDataSource();
});

// Repository Providers
final coachRepositoryProvider = Provider<CoachRepository>((ref) {
  final ds = ref.watch(coachRemoteDataSourceProvider);
  return CoachRepositoryImpl(ds);
});

final coachBookingRepositoryProvider = Provider<CoachBookingRepository>((ref) {
  final remoteDs = ref.watch(coachRemoteDataSourceProvider);
  final localDs = ref.watch(coachLocalDataSourceProvider);
  return CoachBookingRepositoryImpl(remoteDs, localDs);
});

// Search, Filter & Sort Providers
final coachSearchQueryProvider = StateProvider<String>((ref) => '');

final coachFilterProvider =
    StateProvider<CoachFilter>((ref) => const CoachFilter());

final coachSortOptionProvider =
    StateProvider<CoachSortOption>((ref) => CoachSortOption.recommended);

final coachViewModeProvider =
    StateProvider<VenueViewMode>((ref) => VenueViewMode.list);

// Master Coach List Provider
final coachesListProvider = FutureProvider<List<Coach>>((ref) async {
  final repo = ref.watch(coachRepositoryProvider);
  final filter = ref.watch(coachFilterProvider);
  final sortOption = ref.watch(coachSortOptionProvider);
  final query = ref.watch(coachSearchQueryProvider);
  final locationAsync = ref.watch(locationProvider);

  final updatedFilter = filter.copyWith(searchQuery: query);

  final locData = locationAsync.asData?.value;
  final lat = locData?.latitude;
  final lng = locData?.longitude;

  return repo.getCoaches(
    filter: updatedFilter,
    sortOption: sortOption,
    userLat: lat,
    userLng: lng,
  );
});

// Coach Details Provider
final coachDetailsProvider =
    FutureProvider.family<Coach?, String>((ref, id) async {
  final repo = ref.watch(coachRepositoryProvider);
  return repo.getCoachById(id);
});

// Coach Reviews Provider
final coachReviewsProvider =
    FutureProvider.family<List<CoachReview>, String>((ref, coachId) async {
  final repo = ref.watch(coachRepositoryProvider);
  return repo.getCoachReviews(coachId);
});

// Multi-Selection Booking State Providers
final selectedCoachingTypesProvider =
    StateProvider<Set<CoachingType>>((ref) => {CoachingType.oneToOne});

final selectedCoachingTypeProvider =
    StateProvider<CoachingType>((ref) => CoachingType.oneToOne);

final selectedCoachDatesProvider = StateProvider<Set<String>>((ref) {
  final now = DateTime.now();
  final dateStr =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  return {dateStr};
});

final selectedCoachMonthsProvider = StateProvider<Set<String>>((ref) {
  final now = DateTime.now();
  return {'${now.year}-${now.month.toString().padLeft(2, '0')}'};
});

final selectedCoachDateProvider = StateProvider<String>((ref) {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
});

final selectedCoachTimeSlotsProvider =
    StateProvider<Set<TimeSlot>>((ref) => {});

final selectedCoachTimeSlotProvider = StateProvider<TimeSlot?>((ref) => null);

// Coach Availability Provider
final coachAvailabilityProvider = FutureProvider.family<
    List<TimeSlot>,
    ({
      String coachId,
      String date,
      CoachingType coachingType
    })>((ref, params) async {
  final repo = ref.watch(coachBookingRepositoryProvider);
  return repo.getCoachAvailability(
    coachId: params.coachId,
    date: params.date,
    coachingType: params.coachingType,
  );
});

// Active Slot Reservation State
final activeCoachSlotReservationProvider =
    StateProvider<CoachSlotReservation?>((ref) => null);

// User Coach Bookings Notifier
class MyCoachBookingsNotifier
    extends StateNotifier<AsyncValue<List<CoachBooking>>> {
  final CoachBookingRepository _repository;
  final String _userId;

  MyCoachBookingsNotifier(this._repository, {required String userId})
      : _userId = userId,
        super(const AsyncValue.loading()) {
    loadBookings();
  }

  @override
  set state(AsyncValue<List<CoachBooking>> value) {
    if (!mounted) return;
    super.state = value;
  }

  Future<void> loadBookings() async {
    if (!mounted) return;
    state = const AsyncValue.loading();
    try {
      if (_userId.isEmpty) {
        if (!mounted) return;
        state = const AsyncValue.data([]);
        return;
      }
      final list = await _repository.getMyCoachBookings(userId: _userId);
      if (!mounted) return;
      state = AsyncValue.data(list);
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

  Future<void> addBooking(CoachBooking booking) async {
    if (!mounted) return;
    final current = state.asData?.value ?? [];
    state = AsyncValue.data([booking, ...current]);
  }

  Future<bool> cancelBooking(String bookingId, String reason) async {
    final success = await _repository.cancelCoachBooking(
      bookingId: bookingId,
      reason: reason,
    );
    if (success && mounted) {
      await loadBookings();
    }
    return success;
  }
}

final myCoachBookingsProvider = StateNotifierProvider<MyCoachBookingsNotifier,
    AsyncValue<List<CoachBooking>>>((ref) {
  final repo = ref.watch(coachBookingRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  return MyCoachBookingsNotifier(repo, userId: user?.id ?? '');
});

final coachBookingDetailProvider =
    FutureProvider.family<CoachBooking?, String>((ref, bookingId) async {
  final bookingsAsync = ref.watch(myCoachBookingsProvider);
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

// Favorite Coaches Notifier
class FavoriteCoachesNotifier extends StateNotifier<Set<String>> {
  FavoriteCoachesNotifier() : super({'coach_1'});

  void toggleFavorite(String coachId) {
    if (state.contains(coachId)) {
      state = {...state}..remove(coachId);
    } else {
      state = {...state, coachId};
    }
  }

  bool isFavorite(String coachId) => state.contains(coachId);
}

final favoriteCoachesProvider =
    StateNotifierProvider<FavoriteCoachesNotifier, Set<String>>((ref) {
  return FavoriteCoachesNotifier();
});
