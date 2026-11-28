import '../../domain/entities/booking_hold.dart';
import '../../domain/entities/venue_analytics.dart';
import '../../domain/entities/venue_facility.dart';
import '../../domain/entities/venue_owner_profile.dart';
import '../../domain/entities/venue_profile.dart';
import '../../domain/entities/venue_review.dart';
import '../../domain/entities/venue_slot.dart';
import '../repositories/mock_maps_service.dart';

class VenueLocalDataSource {
  final MockMapsService _mapsService = MockMapsService();

  final List<VenueProfile> _venues = [];
  final List<VenueFacility> _facilities = [];
  final List<VenueSlot> _slots = [];
  final List<BookingHold> _holds = [];

  Future<List<VenueProfile>> searchVenues({
    String? query,
    String? sport,
    VenueEnvironment? environment,
    double? maxPrice,
    String? city,
    String? state,
    bool? isVerifiedOnly,
  }) async {
    return _venues.where((v) {
      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        final matchesName = v.name.toLowerCase().contains(q);
        final matchesCity = v.city.toLowerCase().contains(q);
        final matchesSport = v.sports.any((s) => s.toLowerCase().contains(q));
        if (!matchesName && !matchesCity && !matchesSport) return false;
      }
      if (sport != null && sport.isNotEmpty) {
        if (!v.sports.any((s) => s.toLowerCase() == sport.toLowerCase()))
          return false;
      }
      if (environment != null) {
        if (v.environment != environment &&
            v.environment != VenueEnvironment.both) return false;
      }
      if (city != null && city.isNotEmpty) {
        if (v.city.toLowerCase() != city.toLowerCase()) return false;
      }
      if (state != null && state.isNotEmpty) {
        if (v.state.toLowerCase() != state.toLowerCase()) return false;
      }
      if (isVerifiedOnly == true && !v.isVerified) return false;
      return true;
    }).toList();
  }

  Future<List<VenueProfile>> getNearbyVenues({
    required double latitude,
    required double longitude,
    double radiusKm = 50.0,
  }) async {
    return _venues.where((v) {
      final dist = _mapsService.calculateDistanceInKm(
        lat1: latitude,
        lon1: longitude,
        lat2: v.latitude,
        lon2: v.longitude,
      );
      return dist <= radiusKm;
    }).toList();
  }

  Future<VenueProfile?> getVenueDetails(String venueId) async {
    return _venues.firstWhere((v) => v.venueId == venueId,
        orElse: () => _venues.first);
  }

  Future<List<VenueFacility>> getVenueFacilities(String venueId) async {
    return _facilities.where((f) => f.venueId == venueId).toList();
  }

  Future<List<VenueSlot>> getVenueSlots(String venueId, DateTime date) async {
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final existing = _slots.where((s) {
      final sDate = s.date;
      final sKey = '${sDate.year}-${sDate.month.toString().padLeft(2, '0')}-${sDate.day.toString().padLeft(2, '0')}';
      return s.venueId == venueId && sKey == dateKey;
    }).toList();

    if (existing.isNotEmpty) {
      return existing;
    }

    // Auto-generate realistic schedule for the requested date (06:00 to 23:00)
    final hours = [
      ('06:00 AM', '07:00 AM', 450.0, SlotStatus.available, null, null),
      ('07:00 AM', '08:00 AM', 450.0, SlotStatus.booked, 'Rohan Verma', '+91 98111 22334'),
      ('08:00 AM', '09:00 AM', 450.0, SlotStatus.available, null, null),
      ('09:00 AM', '10:00 AM', 450.0, SlotStatus.available, null, null),
      ('10:00 AM', '11:00 AM', 400.0, SlotStatus.available, null, null),
      ('11:00 AM', '12:00 PM', 400.0, SlotStatus.available, null, null),
      ('12:00 PM', '01:00 PM', 350.0, SlotStatus.blocked, 'Field Maintenance', null),
      ('04:00 PM', '05:00 PM', 500.0, SlotStatus.available, null, null),
      ('05:00 PM', '06:00 PM', 550.0, SlotStatus.blocked, 'Walk-in: Coach Karan', '+91 99222 33445'),
      ('06:00 PM', '07:00 PM', 650.0, SlotStatus.booked, 'Jaipur Strikers Club', '+91 97777 88888'),
      ('07:00 PM', '08:00 PM', 700.0, SlotStatus.available, null, null),
      ('08:00 PM', '09:00 PM', 700.0, SlotStatus.available, null, null),
      ('09:00 PM', '10:00 PM', 600.0, SlotStatus.available, null, null),
      ('10:00 PM', '11:00 PM', 500.0, SlotStatus.available, null, null),
    ];

    for (int i = 0; i < hours.length; i++) {
      final h = hours[i];
      _slots.add(
        VenueSlot(
          id: '${venueId}_${dateKey}_$i',
          venueId: venueId,
          date: date,
          startTime: h.$1,
          endTime: h.$2,
          price: h.$3,
          status: h.$4,
          bookedByName: h.$5,
          bookedByPhone: h.$6,
        ),
      );
    }

    return _slots.where((s) {
      final sDate = s.date;
      final sKey = '${sDate.year}-${sDate.month.toString().padLeft(2, '0')}-${sDate.day.toString().padLeft(2, '0')}';
      return s.venueId == venueId && sKey == dateKey;
    }).toList();
  }

  Future<VenueSlot> updateSlotStatus({
    required String slotId,
    required SlotStatus status,
    String? bookedByName,
    String? bookedByPhone,
    String? notes,
    bool? isCheckedIn,
  }) async {
    final idx = _slots.indexWhere((s) => s.id == slotId);
    if (idx == -1) {
      throw Exception('Slot $slotId not found');
    }
    final current = _slots[idx];
    final updated = current.copyWith(
      status: status,
      bookedByName: bookedByName,
      bookedByPhone: bookedByPhone,
      notes: notes,
      isCheckedIn: isCheckedIn ?? current.isCheckedIn,
    );
    _slots[idx] = updated;
    return updated;
  }

  Future<BookingHold> createBookingHold({
    required String venueId,
    required String slotId,
    required String userId,
  }) async {
    // Atomic Double-Booking Lock Check
    int idx = _slots.indexWhere((s) => s.id == slotId);
    final VenueSlot existingSlot;
    if (idx == -1) {
      existingSlot = VenueSlot(
        id: slotId,
        venueId: venueId,
        date: DateTime.now(),
        startTime: '18:00',
        endTime: '19:00',
        price: 500.0,
        status: SlotStatus.available,
      );
      _slots.add(existingSlot);
      idx = _slots.length - 1;
    } else {
      existingSlot = _slots[idx];
    }
    if (existingSlot.status != SlotStatus.available) {
      throw Exception('Slot $slotId is no longer available or already held.');
    }

    final updatedSlot = VenueSlot(
      id: existingSlot.id,
      venueId: existingSlot.venueId,
      date: existingSlot.date,
      startTime: existingSlot.startTime,
      endTime: existingSlot.endTime,
      price: existingSlot.price,
      status: SlotStatus.held,
    );
    _slots[idx] = updatedSlot;

    final hold = BookingHold(
      id: 'hold_${DateTime.now().millisecondsSinceEpoch}',
      venueId: venueId,
      slotId: slotId,
      userId: userId,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      status: HoldStatus.active,
    );
    _holds.add(hold);
    return hold;
  }

  Future<VenueAnalytics> getVenueAnalytics(String venueId) async {
    return const VenueAnalytics(
      bookingsCount: 0,
      occupancyRate: 0.0,
      grossRevenue: 0.0,
      popularHours: 'N/A',
      popularSports: 'N/A',
      cancellationRate: 0.0,
      averageRating: 0.0,
    );
  }

  Future<VenueOwnerProfile> getVenueOwnerProfile(String ownerId) async {
    return VenueOwnerProfile(
      ownerId: ownerId,
      businessName: 'Sports Turf',
      contact: '',
      verificationStatus: 'verified',
      createdAt: DateTime.now(),
    );
  }

  Future<List<VenueReview>> getVenueReviews(String venueId) async {
    return const [];
  }
}
