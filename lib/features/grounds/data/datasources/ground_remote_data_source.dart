import 'package:dio/dio.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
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
import '../../../../core/utils/image_url_helper.dart';

abstract class GroundRemoteDataSource {
  Future<String> uploadPhoto(String filePath);
  Future<List<SportsVenue>> getVenues(
      {String? city, String? groundType, String? sport, String? search});
  Future<SportsVenue?> getVenueById(String id);
  Future<List<SportsVenue>> fetchMyGrounds({String? ownerId});
  Future<SportsVenue> registerGround(Map<String, dynamic> data);
  Future<SportsVenue> updateGround(String id, Map<String, dynamic> data);
  Future<SportsVenue> submitForVerification(String id);
  Future<List<SportsVenue>> fetchGroundVerificationRequests({String? status});
  Future<SportsVenue> verifyGround(String id);
  Future<SportsVenue> rejectGround(String id, String reason);
  Future<SportsVenue> suspendGround(String id, String reason);
  Future<SportsVenue> restoreGround(String id);
  Future<List<BookableResource>> getResourcesForVenue(String venueId);
  Future<List<TimeSlot>> getAvailability(
      {required String resourceId, required String date});
  Future<SlotReservation> reserveSlot({
    required String userId,
    required String venueId,
    required String resourceId,
    required String date,
    required String startTime,
    required String endTime,
  });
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
  });
  Future<List<GroundBooking>> getMyBookings(String userId);
  Future<List<Map<String, dynamic>>> fetchOwnerBookings(String groundId);
  Future<GroundBooking?> getBookingById(String bookingId);
  Future<GroundBooking> cancelBooking(
      {required String bookingId, required String reason});
  Future<GroundBooking> rescheduleBooking({
    required String bookingId,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  });
  Future<VenueCancellationPolicy> getCancellationPolicy(String venueId);
  Future<VenueCancellationPolicy> updateCancellationPolicy(
      String venueId, Map<String, dynamic> data);
  Future<List<VenueEquipment>> getEquipmentsForVenue(String venueId);
  Future<List<VenueReview>> getVenueReviews(String venueId);
  Future<void> deleteGround(String id);
  Future<void> deleteBooking(String bookingId);
}

class GroundRemoteDataSourceImpl implements GroundRemoteDataSource {
  final ApiClient _apiClient;

  GroundRemoteDataSourceImpl(this._apiClient);

  List<dynamic> _unwrapList(dynamic res) {
    if (res == null) return [];
    if (res is List) return res;
    if (res is Map) {
      if (res['data'] is List) return res['data'] as List;
      if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
        return (res['data'] as Map)['data'] as List;
      }
    }
    return [];
  }

  Map<String, dynamic>? _unwrapObject(dynamic res) {
    if (res == null || res is! Map) return null;
    var current = Map<String, dynamic>.from(res);
    while (current.containsKey('data') && current['data'] is Map) {
      current = Map<String, dynamic>.from(current['data'] as Map);
    }
    return current;
  }

  SportsVenue _mapJsonToVenue(Map<String, dynamic> json) {
    final groundType =
        (json['groundType'] ?? 'OUTDOOR').toString().toUpperCase();

    List<String> facilities = [];
    if (json['facilities'] is List) {
      facilities =
          (json['facilities'] as List).map((e) => e.toString()).toList();
    }

    List<String> sports = [];
    if (json['sports'] is List) {
      sports = (json['sports'] as List).map((e) => e.toString()).toList();
    }

    List<String> images = [];
    if (json['images'] is List) {
      images = (json['images'] as List)
          .map((e) => ImageUrlHelper.normalize(e.toString()))
          .where((s) => s.isNotEmpty)
          .toList();
    }
    final cover = images.isNotEmpty
        ? images.first
        : 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?auto=format&fit=crop&w=800&q=80';

    final pricePerHour = (json['pricePerHour'] as num?)?.toDouble() ?? 500.0;
    final startingPriceInPaise = (pricePerHour * 100).toInt();

    final weekendPrice = (json['weekendPrice'] as num?)?.toDouble();
    final peakHourPrice = (json['peakHourPrice'] as num?)?.toDouble();

    final status = (json['verificationStatus'] ??
            (json['isVerified'] == true ? 'VERIFIED' : 'PENDING_VERIFICATION'))
        .toString();
    final isVerifiedBool = status == 'VERIFIED' || json['isVerified'] == true;

    final openTime = json['openingTime']?.toString() ?? '06:00 AM';
    final closeTime = json['closingTime']?.toString() ?? '10:00 PM';

    final createdAtStr = json['createdAt']?.toString();
    final updatedAtStr = json['updatedAt']?.toString();

    String facilityType;
    if (groundType.contains('KABADDI')) {
      facilityType = 'Kabaddi Ground';
    } else if (groundType.contains('KHO')) {
      facilityType = 'Kho-Kho Ground';
    } else if (groundType.contains('BOX')) {
      facilityType = 'Box Cricket Turf';
    } else if (groundType.contains('TENNIS_CRICKET')) {
      facilityType = 'Tennis Cricket Ground';
    } else if (groundType.contains('LEATHER') ||
        groundType == 'CRICKET_GROUND' ||
        groundType == 'STADIUM') {
      facilityType = 'Leather Cricket Ground';
    } else if (groundType.contains('TABLE_TENNIS')) {
      facilityType = 'Table Tennis Court';
    } else if (groundType.contains('PICKLEBALL')) {
      facilityType = 'Pickleball Court';
    } else if (groundType.contains('TENNIS')) {
      facilityType = 'Tennis Court';
    } else if (groundType.contains('FOOTBALL') ||
        groundType.contains('FUTSAL')) {
      facilityType = 'Football Turf';
    } else if (groundType.contains('BADMINTON')) {
      facilityType = 'Badminton Court';
    } else if (groundType.contains('BASKETBALL')) {
      facilityType = 'Basketball Court';
    } else if (groundType.contains('VOLLEYBALL')) {
      facilityType = 'Volleyball Court';
    } else if (groundType.contains('SWIMMING')) {
      facilityType = 'Swimming Pool';
    } else if (groundType.contains('SQUASH')) {
      facilityType = 'Squash Court';
    } else if (groundType.contains('HOCKEY')) {
      facilityType = 'Hockey Ground';
    } else if (groundType.contains('ATHLETICS') ||
        groundType.contains('TRACK')) {
      facilityType = 'Athletics Track';
    } else if (groundType.contains('MULTI')) {
      facilityType = 'Multi-Sport Arena';
    } else if (groundType == 'INDOOR') {
      facilityType = 'Indoor Arena';
    } else {
      facilityType = 'Sports Turf';
    }

    if (sports.isEmpty) {
      if (facilityType.contains('Box Cricket')) {
        sports = ['Box Cricket', 'Cricket'];
      } else if (facilityType.contains('Leather Cricket')) {
        sports = ['Leather Cricket', 'Cricket'];
      } else if (facilityType.contains('Tennis Cricket')) {
        sports = ['Tennis Cricket', 'Cricket'];
      } else if (facilityType.contains('Football')) {
        sports = ['Football', 'Futsal'];
      } else if (facilityType.contains('Badminton')) {
        sports = ['Badminton'];
      } else if (facilityType.contains('Table Tennis')) {
        sports = ['Table Tennis'];
      } else if (facilityType.contains('Tennis')) {
        sports = ['Tennis'];
      } else if (facilityType.contains('Basketball')) {
        sports = ['Basketball'];
      } else if (facilityType.contains('Volleyball')) {
        sports = ['Volleyball'];
      } else if (facilityType.contains('Pickleball')) {
        sports = ['Pickleball'];
      } else if (facilityType.contains('Swimming')) {
        sports = ['Swimming'];
      } else if (facilityType.contains('Kabaddi')) {
        sports = ['Kabaddi'];
      } else if (facilityType.contains('Kho')) {
        sports = ['Kho-Kho'];
      } else if (facilityType.contains('Squash')) {
        sports = ['Squash'];
      } else if (facilityType.contains('Hockey')) {
        sports = ['Hockey'];
      } else if (facilityType.contains('Athletics')) {
        sports = ['Athletics'];
      } else {
        sports = ['Cricket', 'Football', 'Badminton'];
      }
    }

    final hasIndoor = facilities.any((f) => f.toLowerCase() == 'indoor') ||
        groundType == 'INDOOR' ||
        groundType == 'BADMINTON_COURT';
    final hasOutdoor = facilities.any((f) => f.toLowerCase() == 'outdoor') ||
        groundType.contains('LEATHER') ||
        groundType.contains('STADIUM');

    IndoorOutdoorType environmentType;
    if (hasIndoor && hasOutdoor) {
      environmentType = IndoorOutdoorType.both;
    } else if (hasIndoor) {
      environmentType = IndoorOutdoorType.indoor;
    } else {
      environmentType = IndoorOutdoorType.outdoor;
    }

    return SportsVenue(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description:
          (json['description'] ?? 'Modern sports ground facility.').toString(),
      facilityType: facilityType,
      isVerified: isVerifiedBool,
      verificationStatus: status,
      ownerId: json['ownerId']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      suspensionReason: json['suspensionReason']?.toString(),
      coverImage: cover,
      gallery: images.isNotEmpty ? images : [cover],
      address: (json['address'] ?? 'Sports Avenue').toString(),
      city: (json['city'] ?? 'Mumbai').toString(),
      state: (json['state'] ?? 'Maharashtra').toString(),
      country: (json['country'] ?? 'India').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 19.0760,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 72.8777,
      sports: sports.isNotEmpty ? sports : ['Cricket', 'Football', 'Badminton'],
      facilities: facilities.isNotEmpty
          ? facilities
          : ['Parking', 'Changing Room', 'Floodlights', 'Drinking Water'],
      rating: (json['ratingFloat'] as num?)?.toDouble() ?? 4.5,
      reviewCount: 42,
      operatingHours: OperatingHours(
        day: 'All Days',
        openingTime: openTime,
        closingTime: closeTime,
      ),
      contactPhone: (json['contactPhone'] ?? '+91 9999999999').toString(),
      contactEmail: (json['contactEmail'] ?? 'owner@playxera.com').toString(),
      rules: const [
        'Sports footwear mandatory',
        'Please report 10 minutes prior to slot start',
      ],
      startingPriceInPaise: startingPriceInPaise,
      weekendPriceInPaise:
          weekendPrice != null ? (weekendPrice * 100).toInt() : null,
      peakHourPriceInPaise:
          peakHourPrice != null ? (peakHourPrice * 100).toInt() : null,
      indoorOutdoor: environmentType,
      createdAt: createdAtStr != null
          ? DateTime.tryParse(createdAtStr) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: updatedAtStr != null
          ? DateTime.tryParse(updatedAtStr) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  @override
  Future<List<SportsVenue>> getVenues(
      {String? city, String? groundType, String? sport, String? search}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (city != null && city.isNotEmpty) {
        queryParams['city'] = city;
      }
      if (groundType != null && groundType.isNotEmpty) {
        queryParams['groundType'] = groundType;
      }
      if (sport != null && sport.isNotEmpty) {
        queryParams['sport'] = sport;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final res =
          await _apiClient.get('/grounds', queryParameters: queryParams);
      final list = _unwrapList(res);
      return list
          .whereType<Map>()
          .where((m) =>
              m['isVerified'] == true ||
              m['verificationStatus'] == 'VERIFIED')
          .map((m) => _mapJsonToVenue(Map<String, dynamic>.from(m)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue?> getVenueById(String id) async {
    try {
      final res = await _apiClient.get('/grounds/$id');
      final obj = _unwrapObject(res);
      if (obj == null) return null;
      return _mapJsonToVenue(obj);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<BookableResource>> getResourcesForVenue(String venueId) async {
    try {
      final res = await _apiClient.get('/grounds/$venueId/resources');
      final list = _unwrapList(res);
      if (list.isNotEmpty) {
        return list.whereType<Map>().map((r) {
          final isIndoor =
              (r['resourceType'] ?? '').toString().toUpperCase() == 'INDOOR';
          return BookableResource(
            id: (r['id'] ?? 'res_${venueId}_main').toString(),
            venueId: venueId,
            name: (r['name'] ?? 'Main Turf').toString(),
            sportId: (r['sportId'] ?? 'cricket').toString(),
            resourceType: isIndoor ? ResourceType.court : ResourceType.ground,
            indoorOutdoor:
                isIndoor ? IndoorOutdoorType.indoor : IndoorOutdoorType.outdoor,
            capacity: (r['capacity'] as num?)?.toInt() ?? 22,
            description: (r['description'] ?? '').toString(),
            isActive: r['isActive'] == true,
            hourlyPriceInPaise:
                (r['hourlyPriceInPaise'] as num?)?.toInt() ?? 50000,
          );
        }).toList();
      }
    } catch (_) {}

    final venue = await getVenueById(venueId);
    return [
      BookableResource(
        id: 'res_${venueId}_main',
        venueId: venueId,
        name: 'Main Turf / Court',
        sportId: 'cricket',
        resourceType: ResourceType.ground,
        indoorOutdoor: venue?.indoorOutdoor ?? IndoorOutdoorType.outdoor,
        capacity: 22,
        description: 'Primary competition-standard ground',
        isActive: true,
        hourlyPriceInPaise: venue?.startingPriceInPaise ?? 50000,
      ),
    ];
  }

  @override
  Future<List<TimeSlot>> getAvailability(
      {required String resourceId, required String date}) async {
    try {
      // Extract groundId from resourceId if formatted as res_{groundId}_*
      final parts = resourceId.split('_');
      final groundId = parts.length >= 2 ? parts[1] : resourceId;

      final query = <String, dynamic>{'date': date};
      if (resourceId.isNotEmpty) {
        query['resourceId'] = resourceId;
      }
      final res = await _apiClient.get('/grounds/$groundId/slots',
          queryParameters: query);
      final rawList = _unwrapList(res);

      if (rawList.isEmpty) {
        // Fallback default hourly slots
        return List.generate(14, (i) {
          final hour = 6 + i;
          final sH = hour.toString().padLeft(2, '0');
          final eH = (hour + 1).toString().padLeft(2, '0');
          return TimeSlot(
            id: 'slot_${resourceId}_$hour',
            resourceId: resourceId,
            startTime: '$sH:00',
            endTime: '$eH:00',
            status: SlotStatus.available,
            priceInPaise: 50000,
          );
        });
      }

      return rawList.whereType<Map>().map((s) {
        final start = s['startTime']?.toString() ?? '06:00';
        final end = s['endTime']?.toString() ?? '07:00';
        final isAvail = s['isAvailable'] == true;
        final isBooked = s['isBooked'] == true || s['status'] == 'BOOKED';
        final isPast = s['isPast'] == true ||
            s['status'] == 'EXPIRED' ||
            s['status'] == 'PAST';
        final price = (s['price'] as num?)?.toDouble() ?? 500.0;

        SlotStatus status;
        if (isBooked) {
          status = SlotStatus.booked;
        } else if (isPast || !isAvail) {
          status = SlotStatus.expired;
        } else {
          status = SlotStatus.available;
        }

        return TimeSlot(
          id: (s['id'] ?? 'slot_${start}_$end').toString(),
          resourceId: resourceId,
          startTime: start,
          endTime: end,
          status: status,
          priceInPaise: (price * 100).toInt(),
          isBooked: isBooked,
          isPast: isPast || (!isAvail && !isBooked),
        );
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SlotReservation> reserveSlot({
    required String userId,
    required String venueId,
    required String resourceId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    return SlotReservation(
      id: 'res_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      venueId: venueId,
      resourceId: resourceId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      status: ReservationStatus.reserved,
    );
  }

  @override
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
    try {
      final datesToBook = selectedDates.isNotEmpty ? selectedDates : [date];
      final payload = <String, dynamic>{
        'userId': userId,
        'bookingDate': date,
        'startTime': startTime,
        'endTime': endTime,
        'slotId': reservationId,
        'bookingDates': datesToBook,
        'resourceId': resourceId,
        'courtName': resourceName,
        'sport': sportName,
      };
      if (dateSlots.isNotEmpty) {
        payload['dateSlots'] = dateSlots;
      }

      final res =
          await _apiClient.post('/grounds/$venueId/bookings', data: payload);

      List<dynamic> backendBookings = [];
      final obj = _unwrapObject(res);
      if (res is Map && res['bookings'] is List) {
        backendBookings = res['bookings'] as List;
      } else if (res is Map &&
          res['data'] is Map &&
          (res['data'] as Map)['bookings'] is List) {
        backendBookings = (res['data'] as Map)['bookings'] as List;
      } else if (res is Map && res['data'] is List) {
        backendBookings = res['data'] as List;
      }

      if (backendBookings.isNotEmpty) {
        return backendBookings.map((b) {
          final bMap = Map<String, dynamic>.from(b as Map);
          final id = (bMap['id'] ?? '').toString();
          final bDate =
              (bMap['bookingDate']?.toString() ?? date).split('T').first;
          return GroundBooking(
            id: id,
            bookingNumber:
                'GRD-${id.substring(0, id.length > 8 ? 8 : id.length).toUpperCase()}',
            userId: userId,
            venueId: venueId,
            venueName: venueName,
            resourceId: resourceId,
            resourceName: resourceName,
            sportId: sportId,
            sportName: sportName,
            date: bDate,
            startTime: startTime,
            endTime: endTime,
            status: GroundBookingStatus.confirmed,
            paymentId: paymentId,
            amountInPaise: (amountInPaise / datesToBook.length).round(),
            platformFeeInPaise:
                (platformFeeInPaise / datesToBook.length).round(),
            taxInPaise: (taxInPaise / datesToBook.length).round(),
            totalAmountInPaise:
                (totalAmountInPaise / datesToBook.length).round(),
            currency: 'INR',
            selectedEquipments: selectedEquipments,
            qrCodeData: 'PLAYXERA_BOOKING_$id',
            createdAt: DateTime.now(),
          );
        }).toList();
      }

      return datesToBook.map((d) {
        final id = obj?['id']?.toString() ??
            'bk_${DateTime.now().millisecondsSinceEpoch}_$d';
        return GroundBooking(
          id: id,
          bookingNumber:
              'GRD-${id.substring(0, id.length > 8 ? 8 : id.length).toUpperCase()}',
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
          qrCodeData: 'PLAYXERA_BOOKING_$id',
          createdAt: DateTime.now(),
        );
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<GroundBooking>> getMyBookings(String userId) async {
    try {
      final res = await _apiClient.get(
        '/grounds/user/bookings',
        queryParameters: userId.isNotEmpty ? {'userId': userId} : null,
      );
      final rawList = _unwrapList(res);

      return rawList.whereType<Map>().map((b) {
        final id = (b['id'] ?? '').toString();
        final groundObj = b['ground'] is Map ? b['ground'] as Map : null;
        final vName = (groundObj?['name'] ??
                b['venueName'] ??
                b['title'] ??
                'Sports Ground')
            .toString();
        final dateStr = b['bookingDate']?.toString();
        final d = dateStr != null
            ? dateStr.split('T').first
            : DateTime.now().toIso8601String().split('T').first;
        final amt = (b['amount'] as num?)?.toDouble() ?? 500.0;
        final amtPaise = (amt * 100).toInt();

        return GroundBooking(
          id: id,
          bookingNumber:
              'GRD-${id.substring(0, id.length > 8 ? 8 : id.length).toUpperCase()}',
          userId: (b['userId'] ?? userId).toString(),
          venueId: (b['groundId'] ?? b['venueId'] ?? id).toString(),
          venueName: vName,
          resourceId: 'res_$id',
          resourceName: (b['title'] ?? 'Main Court / Turf').toString(),
          sportId: 'cricket',
          sportName: 'Cricket',
          date: d,
          startTime: (b['startTime'] ?? '06:00 AM').toString(),
          endTime: (b['endTime'] ?? '07:00 AM').toString(),
          status: b['status'] == 'CANCELLED'
              ? GroundBookingStatus.cancelled
              : GroundBookingStatus.confirmed,
          paymentId: 'pay_backend',
          amountInPaise: amtPaise,
          platformFeeInPaise: 0,
          taxInPaise: 0,
          totalAmountInPaise: amtPaise,
          currency: 'INR',
          selectedEquipments: const [],
          qrCodeData: 'PLAYXERA_BOOKING_$id',
          createdAt: b['createdAt'] != null
              ? DateTime.tryParse(b['createdAt'].toString()) ?? DateTime.now()
              : DateTime.now(),
        );
      }).toList();
    } catch (e) {
      if (e is UnauthorizedError ||
          (e is AppException && e.statusCode == 401)) {
        return [];
      }
      if (e is AppException) rethrow;
      return [];
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchOwnerBookings(String groundId) async {
    try {
      final res = await _apiClient.get('/grounds/$groundId/owner-bookings');
      final list = _unwrapList(res);
      return list
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<GroundBooking?> getBookingById(String bookingId) async {
    final bookings = await getMyBookings('');
    return bookings.cast<GroundBooking?>().firstWhere(
          (b) => b?.id == bookingId,
          orElse: () => null,
        );
  }

  @override
  Future<GroundBooking> cancelBooking(
      {required String bookingId, required String reason}) async {
    try {
      await _apiClient.patch('/grounds/bookings/$bookingId/cancel');
      final existing = await getBookingById(bookingId);
      if (existing != null) {
        return existing.copyWith(status: GroundBookingStatus.cancelled);
      }
      return GroundBooking(
        id: bookingId,
        bookingNumber: 'GRD-$bookingId',
        userId: '',
        venueId: '',
        venueName: 'Ground',
        resourceId: '',
        resourceName: '',
        sportId: '',
        sportName: '',
        date: '',
        startTime: '',
        endTime: '',
        status: GroundBookingStatus.cancelled,
        paymentId: '',
        amountInPaise: 0,
        platformFeeInPaise: 0,
        taxInPaise: 0,
        totalAmountInPaise: 0,
        currency: 'INR',
        selectedEquipments: const [],
        qrCodeData: '',
        createdAt: DateTime.now(),
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<void> deleteGround(String id) async {
    try {
      await _apiClient.delete('/grounds/$id');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<void> deleteBooking(String bookingId) async {
    try {
      await _apiClient.delete('/grounds/bookings/$bookingId');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<GroundBooking> rescheduleBooking({
    required String bookingId,
    required String newDate,
    required String newStartTime,
    required String newEndTime,
  }) async {
    final booking = await getBookingById(bookingId);
    if (booking != null) {
      return GroundBooking(
        id: booking.id,
        bookingNumber: booking.bookingNumber,
        userId: booking.userId,
        venueId: booking.venueId,
        venueName: booking.venueName,
        resourceId: booking.resourceId,
        resourceName: booking.resourceName,
        sportId: booking.sportId,
        sportName: booking.sportName,
        date: newDate,
        startTime: newStartTime,
        endTime: newEndTime,
        status: booking.status,
        paymentId: booking.paymentId,
        amountInPaise: booking.amountInPaise,
        platformFeeInPaise: booking.platformFeeInPaise,
        taxInPaise: booking.taxInPaise,
        totalAmountInPaise: booking.totalAmountInPaise,
        currency: booking.currency,
        selectedEquipments: booking.selectedEquipments,
        qrCodeData: booking.qrCodeData,
        createdAt: booking.createdAt,
      );
    }
    throw const NotFoundError(message: 'Booking not found');
  }

  @override
  Future<VenueCancellationPolicy> getCancellationPolicy(String venueId) async {
    try {
      final res = await _apiClient.get('/grounds/$venueId/cancellation-policy');
      final obj = _unwrapObject(res);
      if (obj != null) {
        return VenueCancellationPolicy(
          id: (obj['id'] ?? 'pol_$venueId').toString(),
          venueId: venueId,
          minimumCancellationHours:
              (obj['minimumCancellationHours'] as num?)?.toInt() ?? 6,
          refundPercentage:
              (obj['refundPercentage'] as num?)?.toDouble() ?? 80.0,
          allowCancellation: obj['allowCancellation'] != false,
          allowReschedule: obj['allowReschedule'] != false,
          description: (obj['description'] ??
                  'Cancellations allowed up to 6 hours before start time.')
              .toString(),
        );
      }
    } catch (_) {}

    return VenueCancellationPolicy(
      id: 'pol_$venueId',
      venueId: venueId,
      minimumCancellationHours: 6,
      refundPercentage: 80.0,
      allowCancellation: true,
      allowReschedule: true,
      description: 'Cancellations allowed up to 6 hours before start time.',
    );
  }

  @override
  Future<VenueCancellationPolicy> updateCancellationPolicy(
      String venueId, Map<String, dynamic> data) async {
    try {
      final res = await _apiClient.put('/grounds/$venueId/cancellation-policy',
          data: data);
      final obj = _unwrapObject(res);
      if (obj != null) {
        return VenueCancellationPolicy(
          id: (obj['id'] ?? 'pol_$venueId').toString(),
          venueId: venueId,
          minimumCancellationHours:
              (obj['minimumCancellationHours'] as num?)?.toInt() ?? 12,
          refundPercentage:
              (obj['refundPercentage'] as num?)?.toDouble() ?? 100.0,
          allowCancellation: obj['allowCancellation'] != false,
          allowReschedule: obj['allowReschedule'] != false,
          description: (obj['description'] ?? '').toString(),
        );
      }
    } catch (_) {}
    return getCancellationPolicy(venueId);
  }

  @override
  Future<List<VenueEquipment>> getEquipmentsForVenue(String venueId) async {
    try {
      final res = await _apiClient.get('/grounds/$venueId/equipments');
      final list = _unwrapList(res);
      if (list.isNotEmpty) {
        return list.whereType<Map>().map((eq) {
          return VenueEquipment(
            id: (eq['id'] ?? '').toString(),
            venueId: venueId,
            name: (eq['name'] ?? '').toString(),
            pricePerSessionInPaise:
                (eq['pricePerSessionInPaise'] as num?)?.toInt() ?? 10000,
            availableCount: (eq['availableCount'] as num?)?.toInt() ?? 5,
          );
        }).toList();
      }
    } catch (_) {}

    return const [];
  }

  @override
  Future<List<VenueReview>> getVenueReviews(String venueId) async {
    try {
      final res = await _apiClient.get('/grounds/$venueId/reviews');
      final list = _unwrapList(res);
      if (list.isNotEmpty) {
        return list.whereType<Map>().map((rv) {
          final created =
              DateTime.tryParse(rv['createdAt']?.toString() ?? '') ??
                  DateTime.now();
          return VenueReview(
            id: (rv['id'] ?? '').toString(),
            venueId: venueId,
            userId: (rv['userId'] ?? '').toString(),
            userName: (rv['userName'] ?? 'User').toString(),
            rating: (rv['rating'] as num?)?.toDouble() ?? 5.0,
            comment: (rv['comment'] ?? '').toString(),
            createdAt: created,
            isVerifiedBooking: rv['isVerifiedBooking'] != false,
          );
        }).toList();
      }
    } catch (_) {}

    return const [];
  }

  @override
  Future<List<SportsVenue>> fetchMyGrounds({String? ownerId}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (ownerId != null && ownerId.isNotEmpty) {
        queryParams['ownerId'] = ownerId;
      }
      final res = await _apiClient.get(
        '/grounds/my',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      final list = _unwrapList(res);
      var results = list
          .whereType<Map>()
          .where((m) => m['isActive'] != false)
          .map((m) => _mapJsonToVenue(Map<String, dynamic>.from(m)))
          .toList();
      if (ownerId != null && ownerId.isNotEmpty) {
        results = results.where((g) => g.ownerId == ownerId).toList();
      }
      return results;
    } catch (e) {
      if (e is UnauthorizedError) {
        return [];
      }
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue> registerGround(Map<String, dynamic> data) async {
    try {
      final res = await _apiClient.post('/grounds', data: data);
      final obj = _unwrapObject(res);
      if (obj == null) {
        throw const UnknownError(message: 'Failed to create ground');
      }
      return _mapJsonToVenue(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue> updateGround(String id, Map<String, dynamic> data) async {
    try {
      final res = await _apiClient.put('/grounds/$id', data: data);
      final obj = _unwrapObject(res);
      if (obj == null)
        throw const UnknownError(message: 'Failed to update ground');
      return _mapJsonToVenue(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue> submitForVerification(String id) async {
    try {
      final res = await _apiClient.patch('/grounds/$id/submit-verification');
      final obj = _unwrapObject(res);
      if (obj == null)
        throw const UnknownError(message: 'Failed to resubmit ground');
      return _mapJsonToVenue(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<SportsVenue>> fetchGroundVerificationRequests(
      {String? status}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      final res = await _apiClient.get('/admin/grounds/verification-requests',
          queryParameters: queryParams);
      final list = _unwrapList(res);
      return list
          .whereType<Map>()
          .map((m) => _mapJsonToVenue(Map<String, dynamic>.from(m)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue> verifyGround(String id) async {
    try {
      final res = await _apiClient.patch('/admin/grounds/$id/verify');
      final obj = _unwrapObject(res);
      if (obj == null)
        throw const UnknownError(message: 'Failed to verify ground');
      return _mapJsonToVenue(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue> rejectGround(String id, String reason) async {
    try {
      final res = await _apiClient
          .patch('/admin/grounds/$id/reject', data: {'reason': reason});
      final obj = _unwrapObject(res);
      if (obj == null)
        throw const UnknownError(message: 'Failed to reject ground');
      return _mapJsonToVenue(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue> suspendGround(String id, String reason) async {
    try {
      final res = await _apiClient
          .patch('/admin/grounds/$id/suspend', data: {'reason': reason});
      final obj = _unwrapObject(res);
      if (obj == null)
        throw const UnknownError(message: 'Failed to suspend ground');
      return _mapJsonToVenue(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<SportsVenue> restoreGround(String id) async {
    try {
      final res = await _apiClient.patch('/admin/grounds/$id/restore');
      final obj = _unwrapObject(res);
      if (obj == null)
        throw const UnknownError(message: 'Failed to restore ground');
      return _mapJsonToVenue(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<String> uploadPhoto(String filePath) async {
    try {
      final fileName = filePath.split(RegExp(r'[\\/]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });
      final res =
          await _apiClient.upload('/grounds/upload', formData: formData);
      final obj = _unwrapObject(res);
      return obj?['url']?.toString() ?? '';
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }
}
