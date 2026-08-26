import 'coach_enums.dart';

class CoachQualification {
  final String id;
  final String coachId;
  final String title; // e.g. "BCCI Level 2 Coaching Certificate"
  final String issuer; // e.g. "Sports Coaching Federation"
  final int year; // e.g. 2018
  final VerificationStatus verificationStatus;
  final String? documentReference;

  const CoachQualification({
    required this.id,
    required this.coachId,
    required this.title,
    required this.issuer,
    required this.year,
    required this.verificationStatus,
    this.documentReference,
  });
}
