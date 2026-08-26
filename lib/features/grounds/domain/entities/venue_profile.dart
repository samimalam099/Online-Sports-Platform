enum VenueType {
  ground,
  court,
  stadium,
  sportsComplex,
  academyFacility,
}

enum VenueEnvironment {
  indoor,
  outdoor,
  both,
}

class VenueProfile {
  final String venueId;
  final String name;
  final String description;
  final VenueType type;
  final VenueEnvironment environment;
  final List<String> sports;
  final String address;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final List<String> images;
  final String
      verificationStatus; // unverified, pending, verified, rejected, expired
  final double rating;
  final int reviewCount;
  final String ownerId;

  const VenueProfile({
    required this.venueId,
    required this.name,
    required this.description,
    required this.type,
    required this.environment,
    required this.sports,
    required this.address,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.images,
    this.verificationStatus = 'verified',
    required this.rating,
    required this.reviewCount,
    required this.ownerId,
  });

  bool get isVerified => verificationStatus == 'verified';
}
