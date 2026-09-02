import 'booking_enums.dart';

class AcademyMembership {
  final String id;
  final String membershipNumber; // e.g. SP-884920
  final String userId;
  final String academyId;
  final String academyName;
  final String sportId;
  final String sportName;
  final String planId;
  final String planName;
  final String batchId;
  final String batchName;
  final String? coachName;
  final DateTime startDate;
  final DateTime endDate;
  final MembershipStatus status;
  final PaymentStatus paymentStatus;
  final String approvalStatus; // AUTO_APPROVED, PENDING_OWNER
  final DateTime createdAt;

  const AcademyMembership({
    required this.id,
    required this.membershipNumber,
    required this.userId,
    required this.academyId,
    required this.academyName,
    this.sportId = 'cricket',
    required this.sportName,
    this.planId = 'plan_monthly',
    required this.planName,
    this.batchId = 'batch_1',
    required this.batchName,
    this.coachName,
    required this.startDate,
    required this.endDate,
    this.status = MembershipStatus.active,
    this.paymentStatus = PaymentStatus.success,
    this.approvalStatus = 'AUTO_APPROVED',
    required this.createdAt,
  });

  bool get isActive => status == MembershipStatus.active;
  bool get isExpired =>
      status == MembershipStatus.expired || endDate.isBefore(DateTime.now());
}
