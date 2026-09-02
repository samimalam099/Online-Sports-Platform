import '../../../academies/domain/entities/operating_hours.dart';
import '../../domain/entities/bookable_resource.dart';
import '../../domain/entities/ground_booking.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/slot_reservation.dart';
import '../../domain/entities/sports_venue.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/entities/venue_cancellation_policy.dart';
import '../../domain/entities/venue_equipment.dart';
import '../../domain/entities/venue_review.dart';

class GroundLocalDataSource {
  final List<SportsVenue> _venues = [];
  final Map<String, List<BookableResource>> _resources = {};
  final Map<String, List<TimeSlot>> _slots = {}; // key: "${resourceId}_${date}"
  final List<SlotReservation> _reservations = [];
  final List<GroundBooking> _bookings = [];
  final Map<String, List<VenueEquipment>> _equipments = {};
  final Map<String, List<VenueReview>> _reviews = {};
  final Map<String, VenueCancellationPolicy> _cancellationPolicies = {};

  GroundLocalDataSource() {
    _initSampleData();
  }

  void _initSampleData() {
    _venues.addAll([
      SportsVenue(
        id: 'venue_1',
        name: 'Demo Sports Arena',
        description:
            'Premium multi-sport indoor and outdoor complex featuring BWF-approved badminton courts, synthetic tennis courts, floodlit turf cricket, and modern amenities.',
        facilityType: 'Sports Arena',
        isVerified: true,
        coverImage:
            'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
        gallery: [
          'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80',
          'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
          'https://images.unsplash.com/photo-1519861531473-9200262188bf?auto=format&fit=crop&w=800&q=80',
        ],
        address: 'Plot 42, Kings Road, Nirman Nagar',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.8912,
        longitude: 75.7684,
        sports: ['badminton', 'tennis', 'cricket', 'tennis-cricket', 'leather-cricket'],
        facilities: [
          'Parking',
          'Changing Room',
          'Washroom',
          'Drinking Water',
          'Equipment Rental',
          'Floodlights',
          'Seating'
        ],
        rating: 4.7,
        reviewCount: 84,
        operatingHours: const OperatingHours(
          day: 'Mon - Sun',
          openingTime: '06:00 AM',
          closingTime: '11:00 PM',
        ),
        contactPhone: '+91 9829012345',
        contactEmail: 'contact@demosportsarena.com',
        rules: [
          'Non-marking shoes mandatory for indoor badminton courts.',
          'Arrive 10 minutes prior to booked slot time.',
          'Outside food and alcohol not permitted.',
          'Cancellation allowed up to 12 hours before slot start.'
        ],
        startingPriceInPaise: 40000, // ₹400
        indoorOutdoor: IndoorOutdoorType.both,
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
        updatedAt: DateTime.now(),
      ),
      SportsVenue(
        id: 'venue_2',
        name: 'Apex Turf & Football Arena',
        description:
            'Professional FIFA-certified 7-a-side rubber infill artificial turf ground suitable for football, box cricket, and athletic sessions.',
        facilityType: 'Ground',
        isVerified: true,
        coverImage:
            'https://images.unsplash.com/photo-1529900748604-07564a03e7a6?auto=format&fit=crop&w=800&q=80',
        gallery: [
          'https://images.unsplash.com/photo-1529900748604-07564a03e7a6?auto=format&fit=crop&w=800&q=80',
        ],
        address: 'Sector 5, Vaishali Nagar',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.9124,
        longitude: 75.7431,
        sports: ['football', 'cricket', 'tennis-cricket', 'leather-cricket'],
        facilities: [
          'Parking',
          'Floodlights',
          'CCTV',
          'First Aid',
          'Drinking Water'
        ],
        rating: 4.8,
        reviewCount: 120,
        operatingHours: const OperatingHours(
          day: 'Mon - Sun',
          openingTime: '05:00 AM',
          closingTime: '12:00 AM',
        ),
        contactPhone: '+91 9829098765',
        contactEmail: 'info@apexturf.com',
        rules: [
          'Studded boots allowed on turf.',
          'Please clean up before leaving.',
          'Cancellation allowed up to 6 hours before slot start.'
        ],
        startingPriceInPaise: 80000, // ₹800
        indoorOutdoor: IndoorOutdoorType.outdoor,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
        updatedAt: DateTime.now(),
      ),
      SportsVenue(
        id: 'venue_3',
        name: 'Smash Indoor Badminton Club',
        description:
            'Air-conditioned 6-court badminton hall with Yonex synthetic flooring and professional LED shadowless lighting.',
        facilityType: 'Court Complex',
        isVerified: true,
        coverImage:
            'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
        gallery: [
          'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
        ],
        address: 'C-Scheme, Near Statue Circle',
        city: 'Jaipur',
        state: 'Rajasthan',
        country: 'India',
        latitude: 26.9078,
        longitude: 75.8056,
        sports: ['badminton'],
        facilities: [
          'Air Conditioning',
          'Parking',
          'Changing Room',
          'Washroom',
          'Equipment Rental'
        ],
        rating: 4.9,
        reviewCount: 156,
        operatingHours: const OperatingHours(
          day: 'Mon - Sun',
          openingTime: '06:00 AM',
          closingTime: '10:00 PM',
        ),
        contactPhone: '+91 9414011223',
        contactEmail: 'smash@indoorbadminton.in',
        rules: [
          'Strictly non-marking shoes only.',
          'Maximum 4 players per court.'
        ],
        startingPriceInPaise: 35000, // ₹350
        indoorOutdoor: IndoorOutdoorType.indoor,
        createdAt: DateTime.now().subtract(const Duration(days: 120)),
        updatedAt: DateTime.now(),
      ),
      SportsVenue(
        id: 'venue_4',
        name: 'Capital Sports Hub',
        description:
            'Premier Delhi sports hub with indoor basketball court, pickleball courts, and table tennis lounge.',
        facilityType: 'Sports Arena',
        isVerified: true,
        coverImage:
            'https://images.unsplash.com/photo-1546519638-68e109498ffc?auto=format&fit=crop&w=800&q=80',
        gallery: [
          'https://images.unsplash.com/photo-1546519638-68e109498ffc?auto=format&fit=crop&w=800&q=80',
        ],
        address: 'Vasant Kunj Phase 2',
        city: 'Delhi',
        state: 'Delhi',
        country: 'India',
        latitude: 28.5244,
        longitude: 77.1588,
        sports: ['basketball', 'pickleball', 'table-tennis'],
        facilities: [
          'Parking',
          'Cafe',
          'Changing Room',
          'Washroom',
          'Equipment Rental',
          'Air Conditioning'
        ],
        rating: 4.6,
        reviewCount: 92,
        operatingHours: const OperatingHours(
          day: 'Mon - Sun',
          openingTime: '06:00 AM',
          closingTime: '11:00 PM',
        ),
        contactPhone: '+91 9811099887',
        contactEmail: 'capitalsports@hub.com',
        rules: ['Sports attire mandatory.', 'No pets allowed.'],
        startingPriceInPaise: 50000, // ₹500
        indoorOutdoor: IndoorOutdoorType.indoor,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
        updatedAt: DateTime.now(),
      ),
      SportsVenue(
        id: 'venue_5',
        name: 'Bengaluru Turf & Athletics Park',
        description:
            'Sprawling outdoor sports center with a 400m synthetic running track, grass cricket pitch, and floodlit basketball court.',
        facilityType: 'Stadium',
        isVerified: true,
        coverImage:
            'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
        gallery: [
          'https://images.unsplash.com/photo-1531415074968-036ba1b575da?auto=format&fit=crop&w=800&q=80',
        ],
        address: 'Koramangala 4th Block',
        city: 'Bengaluru',
        state: 'Karnataka',
        country: 'India',
        latitude: 12.9352,
        longitude: 77.6245,
        sports: ['athletics', 'cricket', 'basketball'],
        facilities: [
          'Parking',
          'Floodlights',
          'First Aid',
          'Seating',
          'Drinking Water'
        ],
        rating: 4.8,
        reviewCount: 210,
        operatingHours: const OperatingHours(
          day: 'Mon - Sun',
          openingTime: '05:30 AM',
          closingTime: '10:30 PM',
        ),
        contactPhone: '+91 9900012345',
        contactEmail: 'turf@bengaluruathletics.org',
        rules: ['Spikes allowed on track.', 'Clean up after match.'],
        startingPriceInPaise: 60000, // ₹600
        indoorOutdoor: IndoorOutdoorType.outdoor,
        createdAt: DateTime.now().subtract(const Duration(days: 150)),
        updatedAt: DateTime.now(),
      ),
    ]);

    // Bookable Resources
    _resources['venue_1'] = [
      const BookableResource(
        id: 'res_1_1',
        venueId: 'venue_1',
        name: 'Badminton Court 1 (Synthetic)',
        sportId: 'badminton',
        resourceType: ResourceType.court,
        indoorOutdoor: IndoorOutdoorType.indoor,
        capacity: 4,
        description: 'BWF-approved wooden sub-floor synthetic court.',
        isActive: true,
        hourlyPriceInPaise: 40000, // ₹400
      ),
      const BookableResource(
        id: 'res_1_2',
        venueId: 'venue_1',
        name: 'Badminton Court 2 (Synthetic)',
        sportId: 'badminton',
        resourceType: ResourceType.court,
        indoorOutdoor: IndoorOutdoorType.indoor,
        capacity: 4,
        description: 'BWF-approved wooden sub-floor synthetic court.',
        isActive: true,
        hourlyPriceInPaise: 40000, // ₹400
      ),
      const BookableResource(
        id: 'res_1_3',
        venueId: 'venue_1',
        name: 'Tennis Court A (Outdoor Hard Court)',
        sportId: 'tennis',
        resourceType: ResourceType.court,
        indoorOutdoor: IndoorOutdoorType.outdoor,
        capacity: 4,
        description: 'Floodlit acrylic hard court with professional net.',
        isActive: true,
        hourlyPriceInPaise: 60000, // ₹600
      ),
    ];

    _resources['venue_2'] = [
      const BookableResource(
        id: 'res_2_1',
        venueId: 'venue_2',
        name: '7-a-Side Turf Ground A',
        sportId: 'football',
        resourceType: ResourceType.ground,
        indoorOutdoor: IndoorOutdoorType.outdoor,
        capacity: 14,
        description: 'FIFA-grade artificial grass with LED floodlights.',
        isActive: true,
        hourlyPriceInPaise: 120000, // ₹1200
      ),
      const BookableResource(
        id: 'res_2_2',
        venueId: 'venue_2',
        name: 'Box Cricket Arena 1',
        sportId: 'cricket',
        resourceType: ResourceType.arena,
        indoorOutdoor: IndoorOutdoorType.outdoor,
        capacity: 12,
        description: 'Net-enclosed box cricket pitch with high-powered lights.',
        isActive: true,
        hourlyPriceInPaise: 80000, // ₹800
      ),
    ];

    _resources['venue_3'] = [
      const BookableResource(
        id: 'res_3_1',
        venueId: 'venue_3',
        name: 'Court 1 (Wooden Flooring)',
        sportId: 'badminton',
        resourceType: ResourceType.court,
        indoorOutdoor: IndoorOutdoorType.indoor,
        capacity: 4,
        description: 'Teak wood shock-absorbing sub-floor badminton court.',
        isActive: true,
        hourlyPriceInPaise: 35000, // ₹350
      ),
    ];

    _resources['venue_4'] = [
      const BookableResource(
        id: 'res_4_1',
        venueId: 'venue_4',
        name: 'Pickleball Court 1',
        sportId: 'pickleball',
        resourceType: ResourceType.court,
        indoorOutdoor: IndoorOutdoorType.indoor,
        capacity: 4,
        description: 'Standard indoor pickleball court.',
        isActive: true,
        hourlyPriceInPaise: 50000, // ₹500
      ),
    ];

    _resources['venue_5'] = [
      const BookableResource(
        id: 'res_5_1',
        venueId: 'venue_5',
        name: 'Main Turf Cricket Ground',
        sportId: 'cricket',
        resourceType: ResourceType.ground,
        indoorOutdoor: IndoorOutdoorType.outdoor,
        capacity: 22,
        description: 'Full-size natural grass cricket oval with turf pitch.',
        isActive: true,
        hourlyPriceInPaise: 200000, // ₹2000
      ),
    ];

    // Equipments
    _equipments['venue_1'] = [
      const VenueEquipment(
        id: 'eq_1',
        venueId: 'venue_1',
        name: 'Yonex Badminton Racket (Pair)',
        pricePerSessionInPaise: 10000, // ₹100
        availableCount: 8,
      ),
      const VenueEquipment(
        id: 'eq_2',
        venueId: 'venue_1',
        name: 'Feather Shuttlecock Barrel (3 pcs)',
        pricePerSessionInPaise: 15000, // ₹150
        availableCount: 15,
      ),
    ];

    _equipments['venue_2'] = [
      const VenueEquipment(
        id: 'eq_3',
        venueId: 'venue_2',
        name: 'Adidas Size 5 Football',
        pricePerSessionInPaise: 10000, // ₹100
        availableCount: 5,
      ),
      const VenueEquipment(
        id: 'eq_4',
        venueId: 'venue_2',
        name: 'Box Cricket Bat & Ball Set',
        pricePerSessionInPaise: 15000, // ₹150
        availableCount: 4,
      ),
    ];

    // Cancellation Policies
    _cancellationPolicies['venue_1'] = const VenueCancellationPolicy(
      id: 'pol_1',
      venueId: 'venue_1',
      minimumCancellationHours: 12,
      refundPercentage: 80.0,
      allowCancellation: true,
      allowReschedule: true,
      description:
          'Cancel up to 12 hours before slot start time to receive an 80% refund. Rescheduling is free of charge up to 6 hours prior.',
    );

    _cancellationPolicies['venue_2'] = const VenueCancellationPolicy(
      id: 'pol_2',
      venueId: 'venue_2',
      minimumCancellationHours: 6,
      refundPercentage: 90.0,
      allowCancellation: true,
      allowReschedule: true,
      description:
          'Cancel up to 6 hours before slot start time for a 90% refund. Rescheduling allowed once.',
    );

    // Reviews
    _reviews['venue_1'] = [
      VenueReview(
        id: 'rev_1',
        venueId: 'venue_1',
        userId: 'user_101',
        userName: 'Rahul Sharma',
        rating: 5.0,
        comment:
            'Superb synthetic courts with great lighting! Parking was seamless.',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        isVerifiedBooking: true,
      ),
      VenueReview(
        id: 'rev_2',
        venueId: 'venue_1',
        userId: 'user_102',
        userName: 'Priya Verma',
        rating: 4.5,
        comment:
            'Clean changing rooms and courteous staff. Will book regularly.',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        isVerifiedBooking: true,
      ),
    ];

    // Pre-populate sample bookings
    _bookings.add(
      GroundBooking(
        id: 'book_g1',
        bookingNumber: 'GRD-948102',
        userId: 'current_user',
        venueId: 'venue_1',
        venueName: 'Demo Sports Arena',
        resourceId: 'res_1_1',
        resourceName: 'Badminton Court 1 (Synthetic)',
        sportId: 'badminton',
        sportName: 'Badminton',
        date: _formatDate(DateTime.now().add(const Duration(days: 1))),
        startTime: '06:00 PM',
        endTime: '07:00 PM',
        status: GroundBookingStatus.confirmed,
        paymentId: 'PAY-ORD-9912',
        amountInPaise: 40000,
        platformFeeInPaise: 800,
        taxInPaise: 7344,
        totalAmountInPaise: 48144,
        currency: 'INR',
        selectedEquipments: [],
        qrCodeData: 'GRD-948102|venue_1|res_1_1|current_user',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<List<SportsVenue>> getVenues() async {
    return List.from(_venues);
  }

  Future<SportsVenue?> getVenueById(String id) async {
    try {
      return _venues.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<BookableResource>> getResourcesForVenue(String venueId) async {
    return _resources[venueId] ?? [];
  }

  Future<List<VenueEquipment>> getEquipmentsForVenue(String venueId) async {
    return _equipments[venueId] ?? [];
  }

  Future<List<TimeSlot>> getAvailability({
    required String resourceId,
    required String date,
  }) async {
    final key = '${resourceId}_$date';
    if (!_slots.containsKey(key)) {
      // Generate default hourly slots for full operational day
      final defaultSlots = <TimeSlot>[
        TimeSlot(
            id: '${key}_06',
            resourceId: resourceId,
            startTime: '06:00 AM',
            endTime: '07:00 AM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_07',
            resourceId: resourceId,
            startTime: '07:00 AM',
            endTime: '08:00 AM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_08',
            resourceId: resourceId,
            startTime: '08:00 AM',
            endTime: '09:00 AM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_09',
            resourceId: resourceId,
            startTime: '09:00 AM',
            endTime: '10:00 AM',
            status: SlotStatus.booked,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_10',
            resourceId: resourceId,
            startTime: '10:00 AM',
            endTime: '11:00 AM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_16',
            resourceId: resourceId,
            startTime: '04:00 PM',
            endTime: '05:00 PM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_17',
            resourceId: resourceId,
            startTime: '05:00 PM',
            endTime: '06:00 PM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_18',
            resourceId: resourceId,
            startTime: '06:00 PM',
            endTime: '07:00 PM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_19',
            resourceId: resourceId,
            startTime: '07:00 PM',
            endTime: '08:00 PM',
            status: SlotStatus.available,
            priceInPaise: 40000),
        TimeSlot(
            id: '${key}_20',
            resourceId: resourceId,
            startTime: '08:00 PM',
            endTime: '09:00 PM',
            status: SlotStatus.booked,
            priceInPaise: 40000),
      ];
      _slots[key] = defaultSlots;
    }

    // Check active reservations to mark slots reserved
    final activeRes = _reservations.where(
      (r) =>
          r.resourceId == resourceId &&
          r.date == date &&
          r.status == ReservationStatus.reserved &&
          !r.isExpired,
    );

    final currentSlots = _slots[key]!;
    return currentSlots.map((slot) {
      final isReserved = activeRes.any((r) => r.startTime == slot.startTime);
      if (isReserved && slot.status == SlotStatus.available) {
        return slot.copyWith(status: SlotStatus.blocked);
      }
      return slot;
    }).toList();
  }

  Future<SlotReservation> reserveSlot({
    required String userId,
    required String venueId,
    required String resourceId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));
    final reservation = SlotReservation(
      id: 'resv_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      venueId: venueId,
      resourceId: resourceId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      expiresAt: expiresAt,
      status: ReservationStatus.reserved,
    );
    _reservations.add(reservation);
    return reservation;
  }

  Future<GroundBooking> createBooking({
    required String reservationId,
    required String userId,
    required String venueId,
    required String venueName,
    required String resourceId,
    required String resourceName,
    required String sportId,
    required String sportName,
    required String date,
    required String startTime,
    required String endTime,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
    List<VenueEquipment> selectedEquipments = const [],
  }) async {
    final bookingNumber = 'GRD-${100000 + _bookings.length + 1}';
    final booking = GroundBooking(
      id: 'gb_${DateTime.now().millisecondsSinceEpoch}',
      bookingNumber: bookingNumber,
      userId: userId,
      venueId: venueId,
      venueName: venueName,
      resourceId: resourceId,
      resourceName: resourceName,
      sportId: sportId,
      sportName: sportName,
      date: date,
      startTime: startTime,
      endTime: endTime,
      status: GroundBookingStatus.confirmed,
      paymentId: paymentId,
      amountInPaise: amountInPaise,
      platformFeeInPaise: platformFeeInPaise,
      taxInPaise: taxInPaise,
      totalAmountInPaise: totalAmountInPaise,
      currency: 'INR',
      selectedEquipments: selectedEquipments,
      qrCodeData: '$bookingNumber|$venueId|$resourceId|$userId',
      createdAt: DateTime.now(),
    );

    _bookings.add(booking);

    // Update slot status to booked
    final key = '${resourceId}_$date';
    if (_slots.containsKey(key)) {
      _slots[key] = _slots[key]!.map((s) {
        if (s.startTime == startTime) {
          return s.copyWith(status: SlotStatus.booked);
        }
        return s;
      }).toList();
    }

    return booking;
  }

  Future<List<GroundBooking>> getMyBookings(String userId) async {
    return _bookings
        .where((b) => b.userId == userId || userId == 'current_user')
        .toList();
  }

  Future<GroundBooking?> getBookingById(String bookingId) async {
    try {
      return _bookings.firstWhere((b) => b.id == bookingId);
    } catch (_) {
      return null;
    }
  }

  Future<GroundBooking> cancelBooking({
    required String bookingId,
    required String reason,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking not found');
    }
    final updated =
        _bookings[index].copyWith(status: GroundBookingStatus.cancelled);
    _bookings[index] = updated;
    return updated;
  }

  Future<GroundBooking> rescheduleBooking({
    required String bookingId,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  }) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw Exception('Booking not found');
    }
    final existing = _bookings[index];
    final updated = GroundBooking(
      id: existing.id,
      bookingNumber: existing.bookingNumber,
      userId: existing.userId,
      venueId: existing.venueId,
      venueName: existing.venueName,
      resourceId: existing.resourceId,
      resourceName: existing.resourceName,
      sportId: existing.sportId,
      sportName: existing.sportName,
      date: newDate,
      startTime: newStartTime,
      endTime: newEndTime,
      status: GroundBookingStatus.confirmed,
      paymentId: existing.paymentId,
      amountInPaise: existing.amountInPaise,
      platformFeeInPaise: existing.platformFeeInPaise,
      taxInPaise: existing.taxInPaise,
      totalAmountInPaise: existing.totalAmountInPaise,
      currency: existing.currency,
      selectedEquipments: existing.selectedEquipments,
      qrCodeData: existing.qrCodeData,
      createdAt: DateTime.now(),
    );
    _bookings[index] = updated;
    return updated;
  }

  Future<VenueCancellationPolicy> getCancellationPolicy(String venueId) async {
    return _cancellationPolicies[venueId] ??
        VenueCancellationPolicy(
          id: 'default_pol',
          venueId: venueId,
          minimumCancellationHours: 12,
          refundPercentage: 80.0,
          allowCancellation: true,
          allowReschedule: true,
          description:
              'Standard venue policy: Cancellation available up to 12 hours before slot start time for an 80% refund.',
        );
  }

  Future<List<VenueReview>> getVenueReviews(String venueId) async {
    return _reviews[venueId] ?? [];
  }
}
