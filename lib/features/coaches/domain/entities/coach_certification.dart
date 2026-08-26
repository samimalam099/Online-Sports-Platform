class CoachCertification {
  final String id;
  final String coachId;
  final String title;
  final String issuingOrganization;
  final DateTime issueDate;
  final DateTime? expiryDate;
  final String verificationStatus; // verified, pending, rejected
  final String documentReference;

  const CoachCertification({
    required this.id,
    required this.coachId,
    required this.title,
    required this.issuingOrganization,
    required this.issueDate,
    this.expiryDate,
    this.verificationStatus = 'verified',
    required this.documentReference,
  });
}
