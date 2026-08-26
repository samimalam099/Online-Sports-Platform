class TournamentOrganizerProfile {
  final String organizerId;
  final String organizationName;
  final String description;
  final String verificationStatus; // unverified, pending, verified, rejected
  final String contact;
  final DateTime createdAt;

  const TournamentOrganizerProfile({
    required this.organizerId,
    required this.organizationName,
    required this.description,
    this.verificationStatus = 'verified',
    required this.contact,
    required this.createdAt,
  });

  bool get isVerified => verificationStatus == 'verified';
}
