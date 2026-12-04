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
    // Clean production state: all venues persisted in backend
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
    List<Map<String, String>> dateSlots = const [],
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

  Future<List<GroundBooking>> createBooking({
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
    List<String> selectedDates = const [],
    List<Map<String, String>> dateSlots = const [],
  }) async {
    final createdBookings = <GroundBooking>[];

    if (dateSlots.isNotEmpty) {
      for (final ds in dateSlots) {
        final d = ds['bookingDate'] ?? date;
        final sTime = ds['startTime'] ?? startTime;
        final eTime = ds['endTime'] ?? endTime;
        final bookingNumber = 'GRD-${100000 + _bookings.length + 1}';
        final booking = GroundBooking(
          id: 'gb_${DateTime.now().millisecondsSinceEpoch}_$d',
          bookingNumber: bookingNumber,
          userId: userId,
          venueId: venueId,
          venueName: venueName,
          resourceId: resourceId,
          resourceName: resourceName,
          sportId: sportId,
          sportName: sportName,
          date: d,
          startTime: sTime,
          endTime: eTime,
          status: GroundBookingStatus.confirmed,
          paymentId: paymentId,
          amountInPaise: (amountInPaise / dateSlots.length).round(),
          platformFeeInPaise: (platformFeeInPaise / dateSlots.length).round(),
          taxInPaise: (taxInPaise / dateSlots.length).round(),
          totalAmountInPaise: (totalAmountInPaise / dateSlots.length).round(),
          currency: 'INR',
          selectedEquipments: selectedEquipments,
          qrCodeData: '$bookingNumber|$venueId|$resourceId|$userId',
          createdAt: DateTime.now(),
        );

        _bookings.add(booking);
        createdBookings.add(booking);

        final key = '${resourceId}_$d';
        if (_slots.containsKey(key)) {
          _slots[key] = _slots[key]!.map((s) {
            if (s.startTime == sTime) {
              return s.copyWith(status: SlotStatus.booked);
            }
            return s;
          }).toList();
        }
      }
      return createdBookings;
    }

    final datesToBook = selectedDates.isNotEmpty ? selectedDates : [date];

    for (final d in datesToBook) {
      final bookingNumber = 'GRD-${100000 + _bookings.length + 1}';
      final booking = GroundBooking(
        id: 'gb_${DateTime.now().millisecondsSinceEpoch}_$d',
        bookingNumber: bookingNumber,
        userId: userId,
        venueId: venueId,
        venueName: venueName,
        resourceId: resourceId,
        resourceName: resourceName,
        sportId: sportId,
        sportName: sportName,
        date: d,
        startTime: startTime,
        endTime: endTime,
        status: GroundBookingStatus.confirmed,
        paymentId: paymentId,
        amountInPaise: (amountInPaise / datesToBook.length).round(),
        platformFeeInPaise: (platformFeeInPaise / datesToBook.length).round(),
        taxInPaise: (taxInPaise / datesToBook.length).round(),
        totalAmountInPaise: (totalAmountInPaise / datesToBook.length).round(),
        currency: 'INR',
        selectedEquipments: selectedEquipments,
        qrCodeData: '$bookingNumber|$venueId|$resourceId|$userId',
        createdAt: DateTime.now(),
      );

      _bookings.add(booking);
      createdBookings.add(booking);

      final key = '${resourceId}_$d';
      if (_slots.containsKey(key)) {
        _slots[key] = _slots[key]!.map((s) {
          if (s.startTime == startTime) {
            return s.copyWith(status: SlotStatus.booked);
          }
          return s;
        }).toList();
      }
    }

    return createdBookings;
  }

  Future<List<GroundBooking>> getMyBookings(String userId) async {
    if (userId.isEmpty) return [];
    return _bookings.where((b) => b.userId == userId).toList();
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
