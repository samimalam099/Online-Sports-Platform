import 'place_type.dart';

class SportsPlace {
  final String id;
  final String name;
  final PlaceType type;
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String state;
  final List<String> sports;
  final double rating;
  final int reviewCount;
  final double? distanceInKm;
  final String? imageUrl;
  final bool isVerified;

  const SportsPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.state,
    required this.sports,
    required this.rating,
    required this.reviewCount,
    this.distanceInKm,
    this.imageUrl,
    this.isVerified = true,
  });

  SportsPlace copyWith({
    String? id,
    String? name,
    PlaceType? type,
    double? latitude,
    double? longitude,
    String? address,
    String? city,
    String? state,
    List<String>? sports,
    double? rating,
    int? reviewCount,
    double? distanceInKm,
    String? imageUrl,
    bool? isVerified,
  }) {
    return SportsPlace(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      sports: sports ?? this.sports,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      distanceInKm: distanceInKm ?? this.distanceInKm,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
