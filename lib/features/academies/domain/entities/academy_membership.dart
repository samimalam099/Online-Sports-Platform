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

  factory AcademyMembership.fromJson(Map<String, dynamic> json) {
    final statusStr = (json['status'] ?? 'ACTIVE').toString().toUpperCase();
    MembershipStatus status = MembershipStatus.active;
    if (statusStr == 'CANCELLED' || statusStr == 'INACTIVE' || statusStr == 'REJECTED') {
      status = MembershipStatus.cancelled;
    } else if (statusStr == 'EXPIRED') {
      status = MembershipStatus.expired;
    } else if (statusStr == 'PENDING') {
      status = MembershipStatus.pending;
    }

    final academyObj = json['academy'] is Map ? json['academy'] as Map : {};
    final sportObj = json['sport'] is Map ? json['sport'] as Map : {};

    final idStr = json['id']?.toString() ?? '';
    final shortId = idStr.length >= 6 ? idStr.substring(0, 6).toUpperCase() : idStr.toUpperCase();

    final startStr = json['startDate']?.toString() ?? json['createdAt']?.toString();
    final endStr = json['endDate']?.toString();

    return AcademyMembership(
      id: idStr,
      membershipNumber: 'MEM-$shortId',
      userId: json['playerId']?.toString() ?? '',
      academyId: json['academyId']?.toString() ?? '',
      academyName: academyObj['name']?.toString() ?? 'Academy',
      sportId: json['sportId']?.toString() ?? 'cricket',
      sportName: sportObj['name']?.toString() ?? 'Cricket',
      planId: 'plan_${json['planName'] ?? 'monthly'}',
      planName: json['planName']?.toString() ?? 'Standard Membership',
      batchId: 'batch_1',
      batchName: 'Regular Batch',
      startDate: startStr != null ? DateTime.tryParse(startStr) ?? DateTime.now() : DateTime.now(),
      endDate: endStr != null ? DateTime.tryParse(endStr) ?? DateTime.now().add(const Duration(days: 30)) : DateTime.now().add(const Duration(days: 30)),
      status: status,
      paymentStatus: PaymentStatus.success,
      approvalStatus: statusStr == 'PENDING' ? 'PENDING_OWNER' : 'AUTO_APPROVED',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now() : DateTime.now(),
    );
  }
}
