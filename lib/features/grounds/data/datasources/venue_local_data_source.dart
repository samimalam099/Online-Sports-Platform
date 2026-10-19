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

  final List<VenueProfile> _venues = [
    const VenueProfile(
      venueId: 'venue_101',
      name: 'Sawai Mansingh International Sports Complex',
      description:
          'Premier sports complex featuring floodlit cricket ground and indoor badminton courts.',
      type: VenueType.sportsComplex,
      environment: VenueEnvironment.both,
      sports: ['Cricket', 'Badminton', 'Tennis'],
      address: 'Janpath, Jaipur, Rajasthan 302005',
      city: 'Jaipur',
      state: 'Rajasthan',
      latitude: 26.8920,
      longitude: 75.8050,
      images: [
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e',
      ],
      verificationStatus: 'verified',
      rating: 4.8,
      reviewCount: 142,
      ownerId: 'owner_101',
    ),
    const VenueProfile(
      venueId: 'venue_102',
      name: 'Siri Fort Badminton & Football Arena',
      description:
          'World-class indoor badminton courts and synthetic turf football field.',
      type: VenueType.court,
      environment: VenueEnvironment.indoor,
      sports: ['Badminton', 'Football', 'Table Tennis'],
      address: 'August Kranti Marg, New Delhi, Delhi 110049',
      city: 'Delhi',
      state: 'Delhi',
      latitude: 28.5510,
      longitude: 77.2180,
      images: [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018',
      ],
      verificationStatus: 'verified',
      rating: 4.9,
      reviewCount: 230,
      ownerId: 'owner_102',
    ),
    const VenueProfile(
      venueId: 'venue_103',
      name: 'Wankhede Turf & Indoor Arena',
      description:
          'Premium outdoor turf and indoor multisport complex in South Mumbai.',
      type: VenueType.ground,
      environment: VenueEnvironment.outdoor,
      sports: ['Cricket', 'Football'],
      address: 'D Road, Churchgate, Mumbai, Maharashtra 400020',
      city: 'Mumbai',
      state: 'Maharashtra',
      latitude: 18.9389,
      longitude: 72.8258,
      images: [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018',
      ],
      verificationStatus: 'verified',
      rating: 4.7,
      reviewCount: 185,
      ownerId: 'owner_103',
    ),
    const VenueProfile(
      venueId: 'venue_104',
      name: 'Kanteerava Sports Turf Complex',
      description:
          'Synthetic turf and outdoor basketball courts located in central Bengaluru.',
      type: VenueType.stadium,
      environment: VenueEnvironment.both,
      sports: ['Basketball', 'Football', 'Tennis'],
      address: 'Kasturba Road, Bengaluru, Karnataka 560001',
      city: 'Bengaluru',
      state: 'Karnataka',
      latitude: 12.9698,
      longitude: 77.5926,
      images: [
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48',
      ],
      verificationStatus: 'verified',
      rating: 4.6,
      reviewCount: 98,
      ownerId: 'owner_104',
    ),
    const VenueProfile(
      venueId: 'venue_105',
      name: 'Green Park Sports Complex',
      description:
          'Historic sports complex with floodlights and locker facilities in Kanpur.',
      type: VenueType.sportsComplex,
      environment: VenueEnvironment.outdoor,
      sports: ['Cricket', 'Volleyball'],
      address: 'Civil Lines, Kanpur, Uttar Pradesh 208001',
      city: 'Kanpur',
      state: 'Uttar Pradesh',
      latitude: 26.4787,
      longitude: 80.3503,
      images: [
        'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e',
      ],
      verificationStatus: 'verified',
      rating: 4.5,
      reviewCount: 64,
      ownerId: 'owner_105',
    ),
    const VenueProfile(
      venueId: 'venue_106',
      name: 'Moin-ul-Haq Multisport Arena',
      description:
          'Spacious sports ground supporting cricket and football matches in Patna.',
      type: VenueType.ground,
      environment: VenueEnvironment.outdoor,
      sports: ['Cricket', 'Football'],
      address: 'Rajendra Nagar, Patna, Bihar 800016',
      city: 'Patna',
      state: 'Bihar',
      latitude: 25.6105,
      longitude: 85.1588,
      images: [
        'https://images.unsplash.com/photo-1574629810360-7efbbe195018',
      ],
      verificationStatus: 'verified',
      rating: 4.4,
      reviewCount: 42,
      ownerId: 'owner_106',
    ),
  ];

  final List<VenueFacility> _facilities = [
    const VenueFacility(
      id: 'fac_1',
      venueId: 'venue_101',
      name: 'Floodlights',
      description: 'High-intensity LED lights for evening matches',
    ),
    const VenueFacility(
      id: 'fac_2',
      venueId: 'venue_101',
      name: 'Changing Rooms',
      description: 'Clean lockers & showers',
    ),
    const VenueFacility(
      id: 'fac_3',
      venueId: 'venue_101',
      name: 'Parking',
      description: 'Free parking for 100+ vehicles',
    ),
  ];

  final List<VenueSlot> _slots = [
    VenueSlot(
      id: 'slot_101',
      venueId: 'venue_101',
      date: DateTime.now().add(const Duration(days: 1)),
      startTime: '06:00 PM',
      endTime: '07:00 PM',
      price: 450.0,
      status: SlotStatus.available,
    ),
    VenueSlot(
      id: 'slot_102',
      venueId: 'venue_101',
      date: DateTime.now().add(const Duration(days: 1)),
      startTime: '07:00 PM',
      endTime: '08:00 PM',
      price: 450.0,
      status: SlotStatus.available,
    ),
  ];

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
    final existingSlot = _slots.firstWhere((s) => s.id == slotId);
    if (existingSlot.status != SlotStatus.available) {
      throw Exception('Slot $slotId is no longer available or already held.');
    }

    // Atomic state transition: available -> held
    final updatedSlot = VenueSlot(
      id: existingSlot.id,
      venueId: existingSlot.venueId,
      date: existingSlot.date,
      startTime: existingSlot.startTime,
      endTime: existingSlot.endTime,
      price: existingSlot.price,
      status: SlotStatus.held,
    );
    final slotIdx = _slots.indexWhere((s) => s.id == slotId);
    _slots[slotIdx] = updatedSlot;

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
      bookingsCount: 84,
      occupancyRate: 0.88,
      grossRevenue: 37800.0,
      popularHours: '06:00 PM - 09:00 PM',
      popularSports: 'Cricket, Badminton',
      cancellationRate: 0.04,
      averageRating: 4.8,
    );
  }

  Future<VenueOwnerProfile> getVenueOwnerProfile(String ownerId) async {
    return VenueOwnerProfile(
      ownerId: ownerId,
      businessName: 'Apex Sports Properties Pvt Ltd',
      contact: '+91 98765 43210',
      verificationStatus: 'verified',
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
    );
  }

  Future<List<VenueReview>> getVenueReviews(String venueId) async {
    return [
      VenueReview(
        id: 'rev_1',
        venueId: venueId,
        userId: 'usr_101',
        userName: 'Rahul Sharma',
        userAvatar: '',
        rating: 5.0,
        comment: 'Excellent synthetic turf and bright floodlights!',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        isVerifiedBooking: true,
      ),
    ];
  }
}
