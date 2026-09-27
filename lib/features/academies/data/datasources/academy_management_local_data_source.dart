import '../../domain/entities/academy_analytics.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/entities/academy_batch.dart';
import '../../domain/entities/academy_coach_relationship.dart';
import '../../domain/entities/academy_facility.dart';
import '../../domain/entities/academy_fee_plan.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/academy_membership_plan.dart';
import '../../domain/entities/academy_sport.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/batch_schedule.dart';
import '../../domain/entities/booking_enums.dart';
import '../../domain/entities/training_session.dart';
import '../../../coaches/domain/entities/coach_availability.dart';
import '../../../coaches/domain/entities/coach_booking.dart';
import '../../../coaches/domain/entities/coach_certification.dart';
import '../../../coaches/domain/entities/coach_enums.dart';
import '../../../coaches/domain/entities/coach_review.dart';

class AcademyManagementLocalDataSource {
  final List<AcademySport> _sports = [
    const AcademySport(
        id: 'as_1',
        academyId: 'academy_101',
        sportId: 'badminton',
        skillLevels: ['beginner', 'intermediate', 'advanced']),
    const AcademySport(
        id: 'as_2',
        academyId: 'academy_101',
        sportId: 'cricket',
        skillLevels: ['intermediate', 'advanced']),
  ];

  final List<AcademyFacility> _facilities = [
    const AcademyFacility(
      id: 'af_1',
      academyId: 'academy_101',
      venueId: 'v_badminton_1',
      name: 'Indoor Wooden Courts',
      sportId: 'badminton',
      description: '4 BWF standard wooden courts with LED lights',
      accessPolicy: FacilityAccessPolicy.membersOnly,
    ),
    const AcademyFacility(
      id: 'af_2',
      academyId: 'academy_101',
      venueId: 'v_gym_1',
      name: 'High Performance Gym',
      sportId: 'fitness',
      description: 'Equipped for strength & agility conditioning',
      accessPolicy: FacilityAccessPolicy.public,
    ),
  ];

  final List<AcademyFeePlan> _feePlans = [
    const AcademyFeePlan(
      id: 'afp_1',
      academyId: 'academy_101',
      sportId: 'badminton',
      name: 'Monthly Regular Batch',
      amount: 2500.0,
      billingPeriod: FeeBillingPeriod.monthly,
      description: '3 sessions per week (Mon, Wed, Fri)',
    ),
  ];

  final List<AcademyMembershipPlan> _membershipPlans = [
    const AcademyMembershipPlan(
      id: 'plan_101_monthly',
      academyId: 'academy_101',
      sportId: 'badminton',
      name: 'Monthly Pro Training',
      description: 'Full access to intermediate batch & BWF courts',
      duration: 'Monthly',
      durationDays: 30,
      price: 2500.0,
      benefits: [
        MembershipBenefit(
          id: 'ben_1',
          planId: 'plan_101_monthly',
          type: 'freeFacilityBooking',
          value: 2.0,
          rules: '2 hours of free court booking per month',
        ),
      ],
    ),
    const AcademyMembershipPlan(
      id: 'plan_101_quarterly',
      academyId: 'academy_101',
      sportId: 'badminton',
      name: 'Quarterly Championship Batch',
      description: 'Quarterly training with 15% discount & tournament entry',
      duration: 'Quarterly',
      durationDays: 90,
      price: 6500.0,
    ),
  ];

  final List<AcademyBatch> _batches = [
    const AcademyBatch(
      id: 'batch_101',
      academyId: 'academy_101',
      sportId: 'badminton',
      sportName: 'Badminton',
      coachId: 'coach_1',
      coachName: 'Coach Suresh',
      name: 'Morning Junior Badminton',
      level: 'Intermediate',
      ageGroup: 'Under 16',
      daysOfWeek: ['Mon', 'Wed', 'Fri'],
      startTime: '06:00 AM',
      endTime: '07:30 AM',
      capacity: 15,
      currentEnrollment: 12,
      price: 2500.0,
    ),
  ];

  final List<BatchSchedule> _schedules = [
    const BatchSchedule(
        id: 'bs_1',
        batchId: 'batch_101',
        dayOfWeek: 'Monday',
        startTime: '06:00 AM',
        endTime: '07:30 AM'),
  ];

  final List<AcademyMembership> _memberships = [
    AcademyMembership(
      id: 'mem_badminton_101',
      membershipNumber: 'SP-BDM-9021',
      userId: 'usr_101',
      academyId: 'academy_101',
      academyName: 'Apex Sports Academy',
      sportId: 'badminton',
      sportName: 'Badminton',
      planId: 'plan_101_monthly',
      planName: 'Monthly Pro Training',
      batchId: 'batch_101',
      batchName: 'Morning Junior Badminton',
      coachName: 'Coach Suresh',
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      endDate: DateTime.now().add(const Duration(days: 20)),
      status: MembershipStatus.active,
      paymentStatus: PaymentStatus.success,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    AcademyMembership(
      id: 'mem_cricket_102',
      membershipNumber: 'SP-CRK-4412',
      userId: 'usr_101',
      academyId: 'academy_102',
      academyName: 'National Cricket Academy',
      sportId: 'cricket',
      sportName: 'Cricket',
      planId: 'plan_cricket_quarterly',
      planName: 'Quarterly Pro Pitch Pass',
      batchId: 'batch_cricket_eve',
      batchName: 'Evening Leather Ball Batch',
      coachName: 'Coach Vikram',
      startDate: DateTime.now().subtract(const Duration(days: 15)),
      endDate: DateTime.now().add(const Duration(days: 75)),
      status: MembershipStatus.active,
      paymentStatus: PaymentStatus.success,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  final List<AcademyCoachRelationship> _coachRelationships = [
    AcademyCoachRelationship(
      id: 'acr_1',
      academyId: 'academy_101',
      coachId: 'coach_1',
      role: AcademyCoachRole.headCoach,
      status: RelationshipStatus.active,
      startDate: DateTime.now().subtract(const Duration(days: 180)),
    ),
  ];

  List<AcademyCoachRelationship> get coachRelationships => _coachRelationships;

  final List<AttendanceRecord> _attendanceRecords = [
    AttendanceRecord(
      id: 'att_1',
      playerId: 'usr_101',
      batchId: 'batch_101',
      sessionId: 'sess_badminton_mon',
      status: AttendanceStatus.present,
      markedBy: 'coach_1',
      markedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  final List<AcademyAnnouncement> _announcements = [
    AcademyAnnouncement(
      id: 'ann_1',
      academyId: 'academy_101',
      title: 'Summer Tournament Selection Trials',
      content:
          'Trials for upcoming inter-academy championship will take place on Saturday at 8 AM.',
      createdBy: 'academy_admin_1',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  final List<CoachAvailability> _coachAvailabilities = [
    const CoachAvailability(
        coachId: 'coach_1',
        dayOfWeek: 'Monday',
        startTime: '06:00 AM',
        endTime: '11:00 AM'),
    const CoachAvailability(
        coachId: 'coach_1',
        dayOfWeek: 'Wednesday',
        startTime: '06:00 AM',
        endTime: '11:00 AM'),
  ];

  final List<CoachCertification> _coachCertifications = [
    CoachCertification(
      id: 'cert_1',
      coachId: 'coach_1',
      title: 'BWF Level 2 Certified Coach',
      issuingOrganization: 'Badminton World Federation',
      issueDate: DateTime(2021, 5, 10),
      verificationStatus: 'verified',
      documentReference: 'docs/bwf_cert_101.pdf',
    ),
  ];

  final List<TrainingSession> _trainingSessions = [
    TrainingSession(
      id: 'sess_badminton_mon',
      academyId: 'academy_101',
      batchId: 'batch_101',
      coachId: 'coach_1',
      venueId: 'v_badminton_1',
      startTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
      endTime: DateTime.now().add(const Duration(days: 1, hours: 4)),
      capacity: 15,
      currentEnrolled: 12,
    ),
  ];

  final List<TrainingSessionBooking> _sessionBookings = [];
  final List<CoachReview> _coachReviews = [];
  final List<CoachBooking> _coachBookings = [];

  Future<List<AcademySport>> getAcademySports(String academyId) async {
    final list = _sports.where((s) => s.academyId == academyId).toList();
    return list.isNotEmpty || academyId.isEmpty ? list : _sports;
  }

  Future<List<AcademyFacility>> getAcademyFacilities(String academyId,
      {String? sportId}) async {
    final list = _facilities.where((f) {
      if (academyId.isNotEmpty && f.academyId != academyId) return false;
      if (sportId != null && f.sportId != sportId) return false;
      return true;
    }).toList();
    return list.isNotEmpty || academyId.isEmpty ? list : _facilities;
  }

  Future<List<AcademyFeePlan>> getAcademyFeePlans(String academyId) async {
    final list = _feePlans.where((p) => p.academyId == academyId).toList();
    return list.isNotEmpty || academyId.isEmpty ? list : _feePlans;
  }

  Future<List<AcademyMembershipPlan>> getMembershipPlans(String academyId,
      {String? sportId}) async {
    final list = _membershipPlans.where((p) {
      if (academyId.isNotEmpty && p.academyId != academyId) return false;
      if (sportId != null && p.sportId != sportId) return false;
      return true;
    }).toList();
    return list.isNotEmpty || academyId.isEmpty ? list : _membershipPlans;
  }

  Future<List<AcademyBatch>> getAcademyBatches(String academyId,
      {String? sportId}) async {
    final list = _batches.where((b) {
      if (academyId.isNotEmpty && b.academyId != academyId) return false;
      if (sportId != null && b.sportId != sportId) return false;
      return true;
    }).toList();
    return list.isNotEmpty || academyId.isEmpty ? list : _batches;
  }

  Future<List<BatchSchedule>> getBatchSchedules(String batchId) async {
    return _schedules.where((s) => s.batchId == batchId).toList();
  }

  Future<List<AcademyMembership>> getPlayerMemberships(String playerId) async {
    return _memberships.where((m) => playerId.isEmpty || m.userId == playerId).toList();
  }

  Future<AcademyMembership> joinAcademy({
    required String playerId,
    required String academyId,
    required String sportId,
    required String batchId,
    required String planId,
    required String paymentMethod,
  }) async {
    // 1. Capacity Check
    final batchIdx = _batches.indexWhere((b) => b.id == batchId);
    if (batchIdx != -1) {
      final batch = _batches[batchIdx];
      if (batch.isFull) {
        throw Exception(
            'Batch ${batch.name} is full. Capacity: ${batch.capacity}');
      }
    }

    // 2. Duplicate Active Membership Check - Return existing active pass if already enrolled
    try {
      final existing = _memberships.firstWhere(
        (m) =>
            m.userId == playerId &&
            m.academyId == academyId &&
            m.sportId == sportId &&
            m.isActive,
      );
      return existing;
    } catch (_) {}

    // 3. Create active membership upon payment
    final membership = AcademyMembership(
      id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
      membershipNumber:
          'SP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      userId: playerId,
      academyId: academyId,
      academyName: 'Apex Sports Academy',
      sportId: sportId,
      sportName: sportId.toUpperCase(),
      planId: planId,
      planName: 'Monthly Membership Plan',
      batchId: batchId,
      batchName: 'Selected Training Batch',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      status: MembershipStatus.active,
      paymentStatus: PaymentStatus.success,
      createdAt: DateTime.now(),
    );

    _memberships.insert(0, membership);

    if (batchIdx != -1) {
      _batches[batchIdx] = AcademyBatch(
        id: _batches[batchIdx].id,
        academyId: _batches[batchIdx].academyId,
        sportId: _batches[batchIdx].sportId,
        sportName: _batches[batchIdx].sportName,
        coachId: _batches[batchIdx].coachId,
        coachName: _batches[batchIdx].coachName,
        name: _batches[batchIdx].name,
        level: _batches[batchIdx].level,
        ageGroup: _batches[batchIdx].ageGroup,
        daysOfWeek: _batches[batchIdx].daysOfWeek,
        startTime: _batches[batchIdx].startTime,
        endTime: _batches[batchIdx].endTime,
        capacity: _batches[batchIdx].capacity,
        currentEnrollment: _batches[batchIdx].currentEnrollment + 1,
        price: _batches[batchIdx].price,
      );
    }

    return membership;
  }

  Future<AcademyMembership> renewMembership({
    required String membershipId,
    required String planId,
  }) async {
    final idx = _memberships.indexWhere((m) => m.id == membershipId);
    if (idx == -1) throw Exception('Membership not found');

    final old = _memberships[idx];
    final extendedEndDate =
        (old.endDate.isBefore(DateTime.now()) ? DateTime.now() : old.endDate)
            .add(const Duration(days: 30));

    final renewed = AcademyMembership(
      id: old.id,
      membershipNumber: old.membershipNumber,
      userId: old.userId,
      academyId: old.academyId,
      academyName: old.academyName,
      sportId: old.sportId,
      sportName: old.sportName,
      planId: planId,
      planName: old.planName,
      batchId: old.batchId,
      batchName: old.batchName,
      startDate: old.startDate,
      endDate: extendedEndDate,
      status: MembershipStatus.active,
      paymentStatus: PaymentStatus.success,
      createdAt: DateTime.now(),
    );

    _memberships[idx] = renewed;
    return renewed;
  }

  Future<bool> leaveAcademy(String membershipId) async {
    final idx = _memberships.indexWhere((m) => m.id == membershipId);
    if (idx != -1) {
      final old = _memberships[idx];
      _memberships[idx] = AcademyMembership(
        id: old.id,
        membershipNumber: old.membershipNumber,
        userId: old.userId,
        academyId: old.academyId,
        academyName: old.academyName,
        sportId: old.sportId,
        sportName: old.sportName,
        planId: old.planId,
        planName: old.planName,
        batchId: old.batchId,
        batchName: old.batchName,
        startDate: old.startDate,
        endDate: DateTime.now(),
        status: MembershipStatus.cancelled,
        paymentStatus: old.paymentStatus,
        createdAt: old.createdAt,
      );
      return true;
    }
    return false;
  }

  Future<bool> validateFacilityAccess(String facilityId, String userId) async {
    final fac = _facilities.firstWhere(
      (f) => f.id == facilityId,
      orElse: () => throw Exception('Facility not found'),
    );
    if (fac.accessPolicy == FacilityAccessPolicy.public) return true;

    final hasActive = _memberships.any(
      (m) =>
          m.userId == userId &&
          m.academyId == fac.academyId &&
          m.isActive &&
          m.endDate.isAfter(DateTime.now()),
    );
    return hasActive;
  }

  Future<List<TrainingSession>> getTrainingSessions(
    String academyId, {
    String? batchId,
  }) async {
    final list = _trainingSessions.where((s) {
      if (academyId.isNotEmpty && s.academyId != academyId) return false;
      if (batchId != null && s.batchId != batchId) return false;
      return true;
    }).toList();
    return list.isNotEmpty || academyId.isEmpty ? list : _trainingSessions;
  }

  Future<TrainingSessionBooking> bookTrainingSession({
    required String sessionId,
    required String playerId,
    required String membershipId,
  }) async {
    final sessionIdx = _trainingSessions.indexWhere((s) => s.id == sessionId);
    if (sessionIdx == -1) throw Exception('Session not found');

    final session = _trainingSessions[sessionIdx];
    if (session.isFull) throw Exception('Training session is full.');

    final booking = TrainingSessionBooking(
      id: 'tbk_${DateTime.now().millisecondsSinceEpoch}',
      sessionId: sessionId,
      playerId: playerId,
      membershipId: membershipId,
      status: SessionBookingStatus.booked,
      createdAt: DateTime.now(),
    );

    _sessionBookings.add(booking);

    _trainingSessions[sessionIdx] = TrainingSession(
      id: session.id,
      academyId: session.academyId,
      batchId: session.batchId,
      coachId: session.coachId,
      venueId: session.venueId,
      startTime: session.startTime,
      endTime: session.endTime,
      status: session.status,
      capacity: session.capacity,
      currentEnrolled: session.currentEnrolled + 1,
    );

    return booking;
  }

  Future<AttendanceRecord> markAttendance({
    required String playerId,
    required String batchId,
    required String sessionId,
    required AttendanceStatus status,
    required String markedBy,
  }) async {
    final record = AttendanceRecord(
      id: 'att_${DateTime.now().millisecondsSinceEpoch}',
      playerId: playerId,
      batchId: batchId,
      sessionId: sessionId,
      status: status,
      markedBy: markedBy,
      markedAt: DateTime.now(),
    );
    _attendanceRecords.add(record);
    return record;
  }

  Future<List<AttendanceRecord>> getPlayerAttendance(String playerId) async {
    return _attendanceRecords.where((a) => a.playerId == playerId).toList();
  }

  Future<List<AcademyAnnouncement>> getAnnouncements(String academyId) async {
    return _announcements.where((a) => a.academyId == academyId).toList();
  }

  Future<AcademyAnnouncement> createAnnouncement({
    required String academyId,
    required String title,
    required String content,
    required String createdBy,
  }) async {
    final ann = AcademyAnnouncement(
      id: 'ann_${DateTime.now().millisecondsSinceEpoch}',
      academyId: academyId,
      title: title,
      content: content,
      createdBy: createdBy,
      createdAt: DateTime.now(),
    );
    _announcements.insert(0, ann);
    return ann;
  }

  Future<CoachBooking> bookCoachSession({
    required String coachId,
    required String playerId,
    required String sportId,
    required String date,
    required String startTime,
    required String endTime,
    required double price,
    String? venueId,
  }) async {
    final conflict = _coachBookings.any(
      (b) =>
          b.coachId == coachId &&
          b.date == date &&
          b.startTime == startTime &&
          b.status != CoachBookingStatus.cancelled,
    );
    if (conflict) {
      throw Exception('Coach is already booked for this slot.');
    }

    final booking = CoachBooking(
      id: 'cbk_${DateTime.now().millisecondsSinceEpoch}',
      bookingNumber:
          'COACH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      userId: playerId,
      coachId: coachId,
      coachName: 'Coach Suresh',
      pricingPlanId: 'plan_1',
      coachingType: CoachingType.oneToOne,
      sportId: sportId,
      sportName: sportId.toUpperCase(),
      date: date,
      startTime: startTime,
      endTime: endTime,
      status: CoachBookingStatus.confirmed,
      paymentId: 'pay_coach_1',
      amountInPaise: (price * 100).toInt(),
      platformFeeInPaise: 5000,
      taxInPaise: 9000,
      totalAmountInPaise: (price * 100).toInt() + 14000,
      currency: 'INR',
      qrCodeData: 'qr_coach_booking',
      createdAt: DateTime.now(),
    );

    _coachBookings.add(booking);
    return booking;
  }

  Future<List<CoachBooking>> getCoachBookings(String id,
      {bool isCoach = false}) async {
    return _coachBookings
        .where((b) => isCoach ? b.coachId == id : b.userId == id)
        .toList();
  }

  Future<CoachReview> addCoachReview(CoachReview review) async {
    _coachReviews.insert(0, review);
    return review;
  }

  Future<List<CoachReview>> getCoachReviews(String coachId) async {
    return _coachReviews.where((r) => r.coachId == coachId).toList();
  }

  Future<List<CoachAvailability>> getCoachAvailability(String coachId) async {
    return _coachAvailabilities.where((c) => c.coachId == coachId).toList();
  }

  Future<List<CoachCertification>> getCoachCertifications(
      String coachId) async {
    return _coachCertifications.where((c) => c.coachId == coachId).toList();
  }

  Future<AcademyAnalytics> getAcademyAnalytics(String academyId) async {
    return const AcademyAnalytics(
      activeMembers: 48,
      newMembersThisMonth: 6,
      attendanceRate: 0.92,
      monthlyBookings: 124,
      grossRevenue: 120000.0,
      retentionRate: 0.88,
    );
  }
}
