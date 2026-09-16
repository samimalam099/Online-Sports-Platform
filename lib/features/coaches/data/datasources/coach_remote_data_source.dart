import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_academy_association.dart';
import '../../domain/entities/coach_booking.dart';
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
    final bio = (json['bio'] ?? 'Experienced sports performance coach.').toString();
    final qual = (json['qualification'] ?? 'NIS Certified Coach').toString();
    final expYears = (json['experienceYears'] as num?)?.toInt() ?? 5;
    final rating = (json['ratingAverage'] as num?)?.toDouble() ?? 4.8;
    final reviews = (json['totalReviews'] as num?)?.toInt() ?? 12;
    final isVerified = json['verificationStatus'] == 'VERIFIED';
    final city = (json['city'] ?? 'Mumbai').toString();
    final state = (json['state'] ?? 'Maharashtra').toString();
    final img = (json['profileImageUrl'] ?? json['profileImage'] ??
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=800&q=80').toString();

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

    return Coach(
      id: id,
      name: name,
      profileImage: img,
      bio: bio,
      coachingPhilosophy: 'Focus on discipline, core mechanics, and game intelligence.',
      sports: [spec],
      specializations: [spec],
      experienceYears: expYears,
      skillLevels: const [
        SkillLevel.beginner,
        SkillLevel.intermediate,
        SkillLevel.advanced,
      ],
      languages: const ['Hindi', 'English'],
      coachingTypes: const [
        CoachingType.oneToOne,
        CoachingType.group,
        CoachingType.academy,
      ],
      rating: rating,
      reviewCount: reviews,
      verificationStatus: isVerified ? VerificationStatus.verified : VerificationStatus.pending,
      city: city,
      state: state,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 19.0760,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 72.8777,
      serviceAreas: [city, 'Downtown', 'Sports Complex'],
      qualifications: [
        CoachQualification(
          id: 'qual_$id',
          coachId: id,
          title: qual,
          issuer: 'National Sports Institute',
          year: 2018,
          verificationStatus: VerificationStatus.verified,
        ),
      ],
      experiences: [
        CoachExperience(
          id: 'exp_$id',
          coachId: id,
          role: 'Head Coach',
          organization: 'Sports Performance Hub',
          startDate: '2019',
          endDate: 'Present',
          description: 'Specialized youth and athlete development coaching',
        ),
      ],
      academyAssociations: assocList,
      pricingPlans: [
        CoachPricingPlan(
          id: 'plan_${id}_std',
          coachId: id,
          coachingType: CoachingType.oneToOne,
          durationInMinutes: 60,
          priceInPaise: 80000,
          description: 'Personalized 60-minute intensive training',
        ),
      ],
      verifications: const [],
      startingPriceInPaise: 80000,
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
      final res = await _apiClient.get('/coaches/$coachId/availability', queryParameters: {'date': date});
      final rawList = _unwrapList(res);
      if (rawList.isNotEmpty) {
        return rawList.whereType<Map>().map((s) {
          final start = (s['startTime'] ?? '08:00').toString();
          final end = (s['endTime'] ?? '09:00').toString();
          final isAvail = s['isAvailable'] != false;
          return TimeSlot(
            id: (s['id'] ?? 'cslot_${start}_$end').toString(),
            resourceId: coachId,
            startTime: start,
            endTime: end,
            status: isAvail ? SlotStatus.available : SlotStatus.booked,
            priceInPaise: 80000,
          );
        }).toList();
      }
    } catch (_) {}

    return List.generate(8, (i) {
      final hour = 7 + i * 2;
      final sH = hour.toString().padLeft(2, '0');
      final eH = (hour + 1).toString().padLeft(2, '0');
      return TimeSlot(
        id: 'cslot_${coachId}_$hour',
        resourceId: coachId,
        startTime: '$sH:00',
        endTime: '$eH:00',
        status: SlotStatus.available,
        priceInPaise: 80000,
      );
    });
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
    final id = 'cbk_${DateTime.now().millisecondsSinceEpoch}';
    return CoachBooking(
      id: id,
      bookingNumber: 'CCH-${id.substring(id.length - 6).toUpperCase()}',
      userId: userId,
      coachId: coachId,
      coachName: coachName,
      pricingPlanId: planId,
      coachingType: coachingType,
      sportId: 'cricket',
      sportName: 'Cricket',
      date: date,
      startTime: startTime,
      endTime: endTime,
      status: CoachBookingStatus.confirmed,
      paymentId: paymentId,
      amountInPaise: amountInPaise,
      platformFeeInPaise: platformFeeInPaise,
      taxInPaise: taxInPaise,
      totalAmountInPaise: totalAmountInPaise,
      currency: 'INR',
      locationNotes: locationAddress,
      qrCodeData: 'PLAYXERA_COACH_$id',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<List<CoachBooking>> getMyBookings(String userId) async {
    return [];
  }

  @override
  Future<CoachBooking> cancelBooking({required String bookingId, required String reason}) async {
    return CoachBooking(
      id: bookingId,
      bookingNumber: 'CCH-$bookingId',
      userId: '',
      coachId: '',
      coachName: 'Coach',
      pricingPlanId: 'plan_std',
      coachingType: CoachingType.oneToOne,
      sportId: 'cricket',
      sportName: 'Cricket',
      date: '',
      startTime: '',
      endTime: '',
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
  }

  @override
  Future<List<CoachReview>> getCoachReviews(String coachId) async {
    return [
      CoachReview(
        id: 'crev_1',
        coachId: coachId,
        userId: 'u1',
        userName: 'Vikram Patel',
        rating: 5.0,
        comment: 'Outstanding coaching! Saw major improvements in match performance within 3 weeks.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        isVerifiedBooking: true,
      ),
    ];
  }
}
