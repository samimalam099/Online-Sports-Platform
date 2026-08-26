class VenueLocation {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final String? placeId;

  const VenueLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.state,
    this.country = 'India',
    required this.postalCode,
    this.placeId,
  });
}
