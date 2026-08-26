class VenueOwnerProfile {
  final String ownerId;
  final String businessName;
  final String contact;
  final String verificationStatus; // verified, pending, rejected
  final DateTime createdAt;

  const VenueOwnerProfile({
    required this.ownerId,
    required this.businessName,
    required this.contact,
    this.verificationStatus = 'verified',
    required this.createdAt,
  });
}
