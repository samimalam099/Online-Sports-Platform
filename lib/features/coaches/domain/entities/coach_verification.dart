import 'coach_enums.dart';

class CoachVerification {
  final String coachId;
  final VerificationType verificationType;
  final VerificationStatus status;
  final DateTime? verifiedAt;
  final DateTime? expiresAt;
  final String verificationReference;

  const CoachVerification({
    required this.coachId,
    required this.verificationType,
    required this.status,
    this.verifiedAt,
    this.expiresAt,
    required this.verificationReference,
  });
}
