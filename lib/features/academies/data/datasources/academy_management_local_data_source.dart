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
  final List<AcademySport> _sports = [];
  final List<AcademyFacility> _facilities = [];
  final List<AcademyFeePlan> _feePlans = [];
  final List<AcademyMembershipPlan> _membershipPlans = [];
  final List<AcademyBatch> _batches = [];
  final List<BatchSchedule> _schedules = [];
  final List<AcademyMembership> _memberships = [];
  final List<AcademyCoachRelationship> _coachRelationships = [];

  List<AcademyCoachRelationship> get coachRelationships => _coachRelationships;

  final List<AttendanceRecord> _attendanceRecords = [];
  final List<AcademyAnnouncement> _announcements = [];
  final List<CoachAvailability> _coachAvailabilities = [];
  final List<CoachCertification> _coachCertifications = [];
  final List<TrainingSession> _trainingSessions = [];
  final List<TrainingSessionBooking> _sessionBookings = [];
  final List<CoachReview> _coachReviews = [];
  final List<CoachBooking> _coachBookings = [];

  AcademyManagementLocalDataSource() {
    _initMockData();
  }

  void _initMockData() {
    final now = DateTime.now();
    _facilities.addAll([
      const AcademyFacility(
        id: 'af_1',
        academyId: 'academy_101',
        venueId: 'venue_1',
        name: 'Members Only Practice Court',
        sportId: 'cricket',
        description: 'Exclusive facility for active members',
        accessPolicy: FacilityAccessPolicy.membersOnly,
      ),
      const AcademyFacility(
        id: 'af_2',
        academyId: 'academy_101',
        venueId: 'venue_1',
        name: 'Public Synthetic Turf',
        sportId: 'cricket',
        description: 'Open to all players and students',
        accessPolicy: FacilityAccessPolicy.public,
      ),
    ]);

    _memberships.add(
      AcademyMembership(
        id: 'mem_1',
        membershipNumber: 'SP-10101',
        userId: 'usr_101',
        academyId: 'academy_101',
        academyName: 'Champions Sports Academy',
        sportName: 'Cricket',
        planName: 'Pro Monthly Membership',
        batchName: 'Morning Batch A',
        startDate: now.subtract(const Duration(days: 10)),
        endDate: now.add(const Duration(days: 30)),
        status: MembershipStatus.active,
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    );
  }

  Future<List<AcademySport>> getAcademySports(String academyId) async {
    return _sports.where((s) => s.academyId == academyId).toList();
  }

  Future<List<AcademyFacility>> getAcademyFacilities(String academyId,
      {String? sportId}) async {
    return _facilities.where((f) {
      if (academyId.isNotEmpty && f.academyId != academyId) return false;
      if (sportId != null && f.sportId != sportId) return false;
      return true;
    }).toList();
  }

  Future<List<AcademyFeePlan>> getAcademyFeePlans(String academyId) async {
    return _feePlans.where((p) => p.academyId == academyId).toList();
  }

  Future<List<AcademyMembershipPlan>> getMembershipPlans(String academyId,
      {String? sportId}) async {
    return _membershipPlans.where((p) {
      if (academyId.isNotEmpty && p.academyId != academyId) return false;
      if (sportId != null && p.sportId != sportId) return false;
      return true;
    }).toList();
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

  Future<List<AttendanceRecord>> getSessionAttendance(String sessionId) async {
    return _attendanceRecords.where((a) => a.sessionId == sessionId).toList();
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
      paymentId: 'pay_${DateTime.now().millisecondsSinceEpoch}',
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
