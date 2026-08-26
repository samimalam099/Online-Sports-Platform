import 'booking_enums.dart';

class AcademyMembership {
  final String id;
  final String membershipNumber; // e.g. SP-884920
  final String userId;
  final String academyId;
  final String academyName;
  final String sportName;
  final String batchName;
  final String? coachName;
  final String planName;
  final DateTime startDate;
  final DateTime endDate;
  final MembershipStatus status;
  final String approvalStatus; // AUTO_APPROVED, PENDING_OWNER
  final DateTime createdAt;

  const AcademyMembership({
    required this.id,
    required this.membershipNumber,
    required this.userId,
    required this.academyId,
    required this.academyName,
    required this.sportName,
    required this.batchName,
    this.coachName,
    required this.planName,
    required this.startDate,
    required this.endDate,
    this.status = MembershipStatus.active,
    this.approvalStatus = 'AUTO_APPROVED',
    required this.createdAt,
  });
}
