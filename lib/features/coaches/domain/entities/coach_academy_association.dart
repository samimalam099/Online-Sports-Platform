import 'coach_enums.dart';

class CoachAcademyAssociation {
  final String id;
  final String coachId;
  final String academyId;
  final String academyName;
  final String role; // Head Coach, Assistant Coach, Specialist Coach
  final VerificationStatus status;
  final String startDate;
  final String? endDate;
  final bool isVerified;

  const CoachAcademyAssociation({
    required this.id,
    required this.coachId,
    required this.academyId,
    required this.academyName,
    required this.role,
    required this.status,
    required this.startDate,
    this.endDate,
    this.isVerified = true,
  });
}
