import '../../domain/entities/place_type.dart';
import '../../domain/entities/sports_place.dart';

class SportsPlaceModel {
  final String id;
  final String name;
  final String type;
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String state;
  final List<String> sports;
  final double rating;
  final int reviewCount;
  final String? imageUrl;
  final bool isVerified;

  const SportsPlaceModel({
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
    this.imageUrl,
    this.isVerified = true,
  });

  factory SportsPlaceModel.fromJson(Map<String, dynamic> json) {
    return SportsPlaceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      sports: (json['sports'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: json['reviewCount'] as int? ?? 10,
      imageUrl: json['imageUrl'] as String?,
      isVerified: json['isVerified'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'city': city,
      'state': state,
      'sports': sports,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrl': imageUrl,
      'isVerified': isVerified,
    };
  }

  SportsPlace toEntity({double? calculatedDistance}) {
    return SportsPlace(
      id: id,
      name: name,
      type: PlaceTypeX.fromString(type),
      latitude: latitude,
      longitude: longitude,
      address: address,
      city: city,
      state: state,
      sports: sports,
      rating: rating,
      reviewCount: reviewCount,
      distanceInKm: calculatedDistance,
      imageUrl: imageUrl,
      isVerified: isVerified,
    );
  }
}
