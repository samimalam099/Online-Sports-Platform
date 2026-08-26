import '../../domain/entities/academy_analytics.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/entities/academy_batch.dart';
import '../../domain/entities/academy_coach_relationship.dart';
import '../../domain/entities/academy_facility.dart';
import '../../domain/entities/academy_fee_plan.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/academy_review.dart';
import '../../domain/entities/academy_sport.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/batch_schedule.dart';
import '../../../coaches/domain/entities/coach_availability.dart';
import '../../../coaches/domain/entities/coach_certification.dart';

import '../../domain/entities/booking_enums.dart';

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
        name: 'Indoor Wooden Courts',
        description: '4 BWF standard wooden courts with LED lights'),
    const AcademyFacility(
        id: 'af_2',
        academyId: 'academy_101',
        name: 'High Performance Gym',
        description: 'Equipped for strength & agility conditioning'),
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
    const AcademyFeePlan(
      id: 'afp_2',
      academyId: 'academy_101',
      sportId: 'badminton',
      name: 'Quarterly Pro Coaching',
      amount: 6500.0,
      billingPeriod: FeeBillingPeriod.quarterly,
      description: '5 sessions per week with dedicated coach evaluation',
    ),
  ];

  final List<AcademyBatch> _batches = [
    const AcademyBatch(
      id: 'batch_101',
      academyId: 'academy_101',
      sportName: 'Badminton',
      name: 'Morning Junior Badminton',
      level: 'Intermediate',
      days: ['Mon', 'Wed', 'Fri'],
      startTime: '06:00 AM',
      endTime: '07:30 AM',
      capacity: 15,
      availableSeats: 3,
      price: 2500.0,
      coachName: 'Coach Suresh',
    ),
  ];

  final List<BatchSchedule> _schedules = [
    const BatchSchedule(
        id: 'bs_1',
        batchId: 'batch_101',
        dayOfWeek: 'Monday',
        startTime: '06:00 AM',
        endTime: '07:30 AM'),
    const BatchSchedule(
        id: 'bs_2',
        batchId: 'batch_101',
        dayOfWeek: 'Wednesday',
        startTime: '06:00 AM',
        endTime: '07:30 AM'),
    const BatchSchedule(
        id: 'bs_3',
        batchId: 'batch_101',
        dayOfWeek: 'Friday',
        startTime: '06:00 AM',
        endTime: '07:30 AM'),
  ];

  final List<AcademyMembership> _memberships = [
    AcademyMembership(
      id: 'mem_101',
      membershipNumber: 'SP-884920',
      userId: 'usr_101',
      academyId: 'academy_101',
      academyName: 'Apex Sports Academy',
      sportName: 'Badminton',
      batchName: 'Morning Junior Badminton',
      planName: 'Monthly Regular Batch',
      startDate: DateTime.now().subtract(const Duration(days: 15)),
      endDate: DateTime.now().add(const Duration(days: 15)),
      status: MembershipStatus.active,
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
    const CoachAvailability(
        coachId: 'coach_1',
        dayOfWeek: 'Friday',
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

  Future<List<AcademySport>> getAcademySports(String academyId) async {
    return _sports.where((s) => s.academyId == academyId).toList();
  }

  Future<List<AcademyFacility>> getAcademyFacilities(String academyId) async {
    return _facilities.where((f) => f.academyId == academyId).toList();
  }

  Future<List<AcademyFeePlan>> getAcademyFeePlans(String academyId) async {
    return _feePlans.where((p) => p.academyId == academyId).toList();
  }

  Future<List<AcademyBatch>> getAcademyBatches(String academyId) async {
    return _batches.where((b) => b.academyId == academyId).toList();
  }

  Future<List<BatchSchedule>> getBatchSchedules(String batchId) async {
    return _schedules.where((s) => s.batchId == batchId).toList();
  }

  Future<List<AcademyMembership>> getPlayerMemberships(String playerId) async {
    return _memberships.where((m) => m.userId == playerId).toList();
  }

  Future<AcademyMembership> joinAcademy({
    required String playerId,
    required String academyId,
    required String batchId,
    required bool autoApprove,
  }) async {
    final membership = AcademyMembership(
      id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
      membershipNumber:
          'SP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      userId: playerId,
      academyId: academyId,
      academyName: 'Apex Sports Academy',
      sportName: 'Badminton',
      batchName: 'Morning Junior Badminton',
      planName: 'Monthly Regular Batch',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      status: autoApprove
          ? MembershipStatus.active
          : MembershipStatus.pendingApproval,
      createdAt: DateTime.now(),
    );
    _memberships.add(membership);
    return membership;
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
