import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_academy_association.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/entities/coach_dashboard_models.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_experience.dart';
import '../../domain/entities/coach_pricing_plan.dart';
import '../../domain/entities/coach_qualification.dart';
import '../../domain/entities/coach_review.dart';
import '../../domain/entities/coach_slot_reservation.dart';

abstract class CoachRemoteDataSource {
  Future<List<Coach>> getCoaches({String? city, String? search, String? sportId, int? minExperience});
  Future<Coach?> getCoachById(String id);
  Future<List<TimeSlot>> getAvailability({required String coachId, required String date});
  Future<CoachSlotReservation> reserveSlot({
    required String userId,
    required String coachId,
    required String date,
    required String startTime,
    required String endTime,
  });
  Future<CoachBooking> createBooking({
    required String reservationId,
    required String userId,
    required String coachId,
    required String coachName,
    required String planId,
    required String planName,
    required String date,
    required String startTime,
    required String endTime,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
    required CoachingType coachingType,
    required String locationAddress,
  });
  Future<List<CoachBooking>> getMyBookings(String userId);
  Future<CoachBooking> cancelBooking({required String bookingId, required String reason});
  Future<List<CoachReview>> getCoachReviews(String coachId);

  // Coach Dashboard Endpoints
  Future<CoachDashboardStats> getCoachDashboardStats();
  Future<List<CoachRequestItem>> getCoachRequests();
  Future<bool> acceptCoachRequest(String requestId);
  Future<bool> rejectCoachRequest(String requestId);
  Future<bool> sendCoachRequest(String coachId, {String? note});
  Future<List<CoachPlayerItem>> getCoachPlayers();
  Future<CoachPlayerItem?> getCoachPlayerDetails(String playerId);
  Future<bool> updateCoachPlayerNotes(String playerId, String notes);
  Future<List<CoachSessionItem>> getCoachSessions();
  Future<CoachSessionItem> createCoachSession(Map<String, dynamic> data);
  Future<bool> cancelCoachSession(String sessionId);
  Future<bool> markSessionAttendance(String sessionId, List<Map<String, dynamic>> records);
  Future<bool> addPlayerPerformance(String playerId, Map<String, dynamic> data);
  Future<List<PerformanceRecordItem>> getPlayerPerformanceHistory(String playerId);
  Future<List<CoachPlanItem>> getCoachPlans();
  Future<CoachPlanItem> createCoachPlan(Map<String, dynamic> data);
  Future<bool> deleteCoachPlan(String planId);
}

class CoachRemoteDataSourceImpl implements CoachRemoteDataSource {
  final ApiClient _apiClient;

  CoachRemoteDataSourceImpl(this._apiClient);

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

  Coach _mapJsonToCoach(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final user = json['user'] is Map ? json['user'] as Map : {};
    final name = (user['name'] ?? json['name'] ?? 'Sports Coach').toString();
    final spec = (json['specialization'] ?? 'Sports Coaching').toString();
    final bio = (json['bio'] ?? '').toString();
    final qual = (json['qualification'] ?? '').toString();
    final expYears = (json['experienceYears'] as num?)?.toInt() ?? 0;
    final rating = (json['ratingAverage'] as num?)?.toDouble() ?? 0.0;
    final reviews = (json['totalReviews'] as num?)?.toInt() ?? 0;
    final isVerified = json['verificationStatus'] == 'VERIFIED';
    final city = (json['city'] ?? '').toString();
    final state = (json['state'] ?? '').toString();
    final rawImg = (json['profileImageUrl'] ?? json['profileImage'] ?? user['profileImage'] ?? '').toString();
    final img = (rawImg.startsWith('http://') || rawImg.startsWith('https://'))
        ? rawImg
        : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=300';
    final sportMap = json['sport'] is Map ? json['sport'] as Map : {};
    final sportName = (sportMap['name'] ?? spec).toString();

    final assocList = <CoachAcademyAssociation>[];
    if (json['academies'] is List) {
      for (final a in json['academies'] as List) {
        if (a is Map && a['academy'] != null) {
          final acad = a['academy'] as Map;
          assocList.add(CoachAcademyAssociation(
            id: 'caa_${acad['id']}',
            coachId: id,
            academyId: (acad['id'] ?? '').toString(),
            academyName: (acad['academyName'] ?? 'Academy').toString(),
            role: (a['role'] ?? 'Coach').toString(),
            status: VerificationStatus.verified,
            startDate: '2022',
            endDate: null,
            isVerified: true,
          ));
        }
      }
    }

    final modeStr = (json['mode'] ?? 'BOTH').toString();
    final coachingTypes = <CoachingType>[];
    if (modeStr == 'ONLINE' || modeStr == 'BOTH') {
      coachingTypes.add(CoachingType.online);
    }
    if (modeStr == 'OFFLINE' || modeStr == 'BOTH') {
      coachingTypes.add(CoachingType.oneToOne);
      coachingTypes.add(CoachingType.group);
    }
    if (coachingTypes.isEmpty) {
      coachingTypes.add(CoachingType.oneToOne);
    }

    final pricingList = <CoachPricingPlan>[];
    if (json['pricingPlans'] is List) {
      for (final p in json['pricingPlans'] as List) {
        if (p is Map) {
          final pId = (p['id'] ?? '').toString();
          final pMode = (p['mode'] ?? 'OFFLINE').toString();
          final dur = (p['durationMinutes'] as num?)?.toInt() ?? 60;
          final price = (p['price'] as num?)?.toDouble() ?? 800.0;
          pricingList.add(CoachPricingPlan(
            id: pId,
            coachId: id,
            coachingType: pMode == 'ONLINE' ? CoachingType.online : CoachingType.oneToOne,
            durationInMinutes: dur,
            priceInPaise: (price * 100).toInt(),
            description: '$dur-minute $pMode coaching session',
          ));
        }
      }
    }
    final hourlyRate = (json['hourlyRate'] as num?)?.toDouble() ?? 800.0;
    if (pricingList.isEmpty) {
      pricingList.add(CoachPricingPlan(
        id: 'plan_${id}_std',
        coachId: id,
        coachingType: CoachingType.oneToOne,
        durationInMinutes: 60,
        priceInPaise: (hourlyRate * 100).toInt(),
        description: '60-minute coaching session',
      ));
    }

    return Coach(
      id: id,
      name: name,
      profileImage: img,
      bio: bio,
      coachingPhilosophy: bio.isNotEmpty ? bio : 'Focus on core mechanics and athletic performance.',
      sports: [sportName],
      specializations: [spec],
      experienceYears: expYears,
      skillLevels: const [
        SkillLevel.beginner,
        SkillLevel.intermediate,
        SkillLevel.advanced,
      ],
      languages: const ['Hindi', 'English'],
      coachingTypes: coachingTypes,
      rating: rating,
      reviewCount: reviews,
      verificationStatus: isVerified ? VerificationStatus.verified : VerificationStatus.pending,
      city: city,
      state: state,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      serviceAreas: [if (city.isNotEmpty) city, if (state.isNotEmpty) state],
      qualifications: qual.isNotEmpty
          ? [
              CoachQualification(
                id: 'qual_$id',
                coachId: id,
                title: qual,
                issuer: 'Sports Association',
                year: 2020,
                verificationStatus: VerificationStatus.verified,
              ),
            ]
          : const [],
      experiences: [
        CoachExperience(
          id: 'exp_$id',
          coachId: id,
          role: spec,
          organization: 'Sports Club',
          startDate: '${DateTime.now().year - expYears}',
          endDate: 'Present',
          description: '$expYears+ years professional sports coaching',
        ),
      ],
      academyAssociations: assocList,
      pricingPlans: pricingList,
      verifications: const [],
      startingPriceInPaise: (hourlyRate * 100).toInt(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<List<Coach>> getCoaches({String? city, String? search, String? sportId, int? minExperience}) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': 50,
      };
      if (city != null && city.isNotEmpty) queryParams['city'] = city;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (sportId != null && sportId.isNotEmpty) queryParams['sportId'] = sportId;
      if (minExperience != null) queryParams['minExperience'] = minExperience;

      final res = await _apiClient.get('/coaches', queryParameters: queryParams);
      final list = _unwrapList(res);

      return list
          .whereType<Map>()
          .map((m) => _mapJsonToCoach(Map<String, dynamic>.from(m)))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<Coach?> getCoachById(String id) async {
    try {
      final res = await _apiClient.get('/coaches/$id');
      final obj = _unwrapObject(res);
      if (obj == null) return null;
      return _mapJsonToCoach(obj);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<TimeSlot>> getAvailability({required String coachId, required String date}) async {
    try {
      final res = await _apiClient.get('/coaches/$coachId/available-slots', queryParameters: {'date': date});
      final rawList = _unwrapList(res);
      return rawList.whereType<Map>().map((s) {
        final start = (s['startTime'] ?? '08:00 AM').toString();
        final end = (s['endTime'] ?? '09:00 AM').toString();
        final isAvail = s['isAvailable'] == true || s['status'] == 'AVAILABLE';
        final price = (s['price'] as num?)?.toDouble() ?? 800.0;
        return TimeSlot(
          id: (s['id'] ?? 'slot_${start}_$end').toString(),
          resourceId: coachId,
          startTime: start,
          endTime: end,
          status: isAvail ? SlotStatus.available : SlotStatus.booked,
          priceInPaise: (price * 100).toInt(),
        );
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<CoachSlotReservation> reserveSlot({
    required String userId,
    required String coachId,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    return CoachSlotReservation(
      id: 'cres_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      coachId: coachId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      status: ReservationStatus.reserved,
    );
  }

  @override
  Future<CoachBooking> createBooking({
    required String reservationId,
    required String userId,
    required String coachId,
    required String coachName,
    required String planId,
    required String planName,
    required String date,
    required String startTime,
    required String endTime,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
    required CoachingType coachingType,
    required String locationAddress,
  }) async {
    try {
      final res = await _apiClient.post(
        '/coach-bookings',
        data: {
          'coachId': coachId,
          'pricingPlanId': planId,
          'mode': coachingType == CoachingType.online ? 'ONLINE' : 'OFFLINE',
          'sessionType': coachingType.displayName,
          'date': date,
          'startTime': startTime,
          'endTime': endTime,
          'locationAddress': locationAddress,
        },
      );

      final data = _unwrapObject(res) ?? (res is Map ? Map<String, dynamic>.from(res) : {});
      final bId = (data['id'] ?? 'cbk_${DateTime.now().millisecondsSinceEpoch}').toString();
      final totalAmt = ((data['amount'] as num?)?.toDouble() ?? (totalAmountInPaise / 100)).toInt() * 100;

      return CoachBooking(
        id: bId,
        bookingNumber: 'CCH-${bId.substring(bId.length > 6 ? bId.length - 6 : 0).toUpperCase()}',
        userId: userId,
        coachId: coachId,
        coachName: coachName,
        pricingPlanId: planId,
        coachingType: coachingType,
        sportId: (data['sportId'] ?? 'general').toString(),
        sportName: 'Sport',
        date: date,
        startTime: startTime,
        endTime: endTime,
        status: CoachBookingStatus.confirmed,
        paymentId: paymentId,
        amountInPaise: totalAmt,
        platformFeeInPaise: platformFeeInPaise,
        taxInPaise: taxInPaise,
        totalAmountInPaise: totalAmt,
        currency: 'INR',
        locationNotes: locationAddress,
        qrCodeData: 'PLAYXERA_COACH_$bId',
        createdAt: DateTime.now(),
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<CoachBooking>> getMyBookings(String userId) async {
    try {
      final res = await _apiClient.get('/coach-bookings/my', queryParameters: userId.isNotEmpty ? {'userId': userId} : null);
      final list = _unwrapList(res);
      return list.whereType<Map>().map((m) {
        final bId = (m['id'] ?? '').toString();
        final coach = m['coach'] is Map ? m['coach'] as Map : {};
        final coachUser = coach['user'] is Map ? coach['user'] as Map : {};
        final cName = (coachUser['name'] ?? 'Coach').toString();
        final date = (m['date'] ?? '').toString();
        final start = (m['startTime'] ?? '').toString();
        final end = (m['endTime'] ?? '').toString();
        final amt = ((m['amount'] as num?)?.toDouble() ?? 0.0) * 100;
        final statusStr = (m['status'] ?? 'CONFIRMED').toString().toUpperCase();

        CoachBookingStatus bStatus = CoachBookingStatus.confirmed;
        if (statusStr == 'CANCELLED') bStatus = CoachBookingStatus.cancelled;
        if (statusStr == 'COMPLETED') bStatus = CoachBookingStatus.completed;
        if (statusStr == 'PENDING') bStatus = CoachBookingStatus.pending;

        return CoachBooking(
          id: bId,
          bookingNumber: 'CCH-${bId.substring(bId.length > 6 ? bId.length - 6 : 0).toUpperCase()}',
          userId: userId,
          coachId: (m['coachId'] ?? '').toString(),
          coachName: cName,
          pricingPlanId: (m['pricingPlanId'] ?? '').toString(),
          coachingType: m['mode'] == 'ONLINE' ? CoachingType.online : CoachingType.oneToOne,
          sportId: (m['sportId'] ?? '').toString(),
          sportName: (m['sport'] is Map ? (m['sport']['name'] ?? 'Sport') : 'Sport').toString(),
          date: date,
          startTime: start,
          endTime: end,
          status: bStatus,
          paymentId: 'pay_online',
          amountInPaise: amt.toInt(),
          platformFeeInPaise: 0,
          taxInPaise: 0,
          totalAmountInPaise: amt.toInt(),
          currency: 'INR',
          locationNotes: (m['locationAddress'] ?? '').toString(),
          qrCodeData: 'PLAYXERA_COACH_$bId',
          createdAt: DateTime.now(),
        );
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<CoachBooking> cancelBooking({required String bookingId, required String reason}) async {
    try {
      final res = await _apiClient.patch('/coach-bookings/$bookingId/cancel', data: {'reason': reason});
      final m = _unwrapObject(res) ?? {};
      final bId = (m['id'] ?? bookingId).toString();
      return CoachBooking(
        id: bId,
        bookingNumber: 'CCH-$bId',
        userId: '',
        coachId: '',
        coachName: 'Coach',
        pricingPlanId: '',
        coachingType: CoachingType.oneToOne,
        sportId: '',
        sportName: '',
        date: (m['date'] ?? '').toString(),
        startTime: (m['startTime'] ?? '').toString(),
        endTime: (m['endTime'] ?? '').toString(),
        status: CoachBookingStatus.cancelled,
        paymentId: '',
        amountInPaise: 0,
        platformFeeInPaise: 0,
        taxInPaise: 0,
        totalAmountInPaise: 0,
        currency: 'INR',
        locationNotes: '',
        qrCodeData: '',
        createdAt: DateTime.now(),
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<CoachReview>> getCoachReviews(String coachId) async {
    try {
      final res = await _apiClient.get('/coaches/$coachId/reviews');
      final list = _unwrapList(res);
      return list.whereType<Map>().map((r) {
        final rId = (r['id'] ?? '').toString();
        final player = r['player'] is Map ? r['player'] as Map : {};
        final pName = (player['name'] ?? 'Player').toString();
        final pId = (player['id'] ?? r['playerId'] ?? '').toString();
        final rating = (r['rating'] as num?)?.toDouble() ?? 5.0;
        final comment = (r['comment'] ?? '').toString();
        final dt = r['createdAt'] != null ? DateTime.parse(r['createdAt'].toString()) : DateTime.now();

        return CoachReview(
          id: rId,
          coachId: coachId,
          userId: pId,
          userName: pName,
          rating: rating,
          comment: comment,
          createdAt: dt,
          isVerifiedBooking: true,
        );
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<CoachDashboardStats> getCoachDashboardStats() async {
    try {
      final res = await _apiClient.get('/coaches/dashboard/stats');
      final m = _unwrapObject(res) ?? {};
      return CoachDashboardStats.fromJson(m);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<CoachRequestItem>> getCoachRequests() async {
    try {
      final res = await _apiClient.get('/coaches/me/requests');
      final list = _unwrapList(res);
      return list.whereType<Map>().map((m) => CoachRequestItem.fromJson(Map<String, dynamic>.from(m))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> acceptCoachRequest(String requestId) async {
    try {
      await _apiClient.patch('/coaches/me/requests/$requestId/accept');
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> rejectCoachRequest(String requestId) async {
    try {
      await _apiClient.patch('/coaches/me/requests/$requestId/reject');
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> sendCoachRequest(String coachId, {String? note}) async {
    try {
      await _apiClient.post('/coaches/me/requests', data: {
        'coachId': coachId,
        if (note != null && note.isNotEmpty) 'note': note,
      });
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<CoachPlayerItem>> getCoachPlayers() async {
    try {
      final res = await _apiClient.get('/coaches/me/players');
      final list = _unwrapList(res);
      return list.whereType<Map>().map((m) => CoachPlayerItem.fromJson(Map<String, dynamic>.from(m))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<CoachPlayerItem?> getCoachPlayerDetails(String playerId) async {
    try {
      final res = await _apiClient.get('/coaches/me/players/$playerId');
      final m = _unwrapObject(res);
      if (m == null) return null;
      return CoachPlayerItem.fromJson(m);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> updateCoachPlayerNotes(String playerId, String notes) async {
    try {
      await _apiClient.patch('/coaches/me/players/$playerId/notes', data: {'notes': notes});
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<CoachSessionItem>> getCoachSessions() async {
    try {
      final res = await _apiClient.get('/coaches/me/sessions');
      final list = _unwrapList(res);
      return list.whereType<Map>().map((m) => CoachSessionItem.fromJson(Map<String, dynamic>.from(m))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<CoachSessionItem> createCoachSession(Map<String, dynamic> data) async {
    try {
      final res = await _apiClient.post('/coaches/me/sessions', data: data);
      final m = _unwrapObject(res) ?? {};
      return CoachSessionItem.fromJson(m);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> cancelCoachSession(String sessionId) async {
    try {
      await _apiClient.delete('/coaches/me/sessions/$sessionId');
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> markSessionAttendance(String sessionId, List<Map<String, dynamic>> records) async {
    try {
      await _apiClient.post('/coaches/me/sessions/$sessionId/attendance', data: {'records': records});
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> addPlayerPerformance(String playerId, Map<String, dynamic> data) async {
    try {
      await _apiClient.post('/coaches/me/players/$playerId/performance', data: data);
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<PerformanceRecordItem>> getPlayerPerformanceHistory(String playerId) async {
    try {
      final res = await _apiClient.get('/coaches/me/players/$playerId/performance');
      final list = _unwrapList(res);
      return list.whereType<Map>().map((m) => PerformanceRecordItem.fromJson(Map<String, dynamic>.from(m))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<List<CoachPlanItem>> getCoachPlans() async {
    try {
      final res = await _apiClient.get('/coaches/me/plans');
      final list = _unwrapList(res);
      return list.whereType<Map>().map((m) => CoachPlanItem.fromJson(Map<String, dynamic>.from(m))).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<CoachPlanItem> createCoachPlan(Map<String, dynamic> data) async {
    try {
      final res = await _apiClient.post('/coaches/me/plans', data: data);
      final m = _unwrapObject(res) ?? {};
      return CoachPlanItem.fromJson(m);
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }

  @override
  Future<bool> deleteCoachPlan(String planId) async {
    try {
      await _apiClient.delete('/coaches/me/plans/$planId');
      return true;
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownError(message: e.toString());
    }
  }
}
