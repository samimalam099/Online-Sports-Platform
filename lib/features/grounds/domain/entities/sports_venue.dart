import '../../../academies/domain/entities/operating_hours.dart';
import 'ground_enums.dart';

class SportsVenue {
  final String id;
  final String name;
  final String description;
  final String
      facilityType; // e.g. "Sports Arena", "Cricket Ground", "Court Complex", "Stadium"
  final bool isVerified;
  final String coverImage;
  final List<String> gallery;
  final String address;
  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final List<String> sports; // e.g. ['badminton', 'tennis', 'cricket']
  final List<String>
      facilities; // e.g. ['Parking', 'Changing Room', 'Floodlights']
  final double rating;
  final int reviewCount;
  final OperatingHours operatingHours;
  final String contactPhone;
  final String contactEmail;
  final List<String> rules;
  final int startingPriceInPaise;
  final IndoorOutdoorType indoorOutdoor;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SportsVenue({
    required this.id,
    required this.name,
    required this.description,
    required this.facilityType,
    required this.isVerified,
    required this.coverImage,
    required this.gallery,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.sports,
    required this.facilities,
    required this.rating,
    required this.reviewCount,
    required this.operatingHours,
    required this.contactPhone,
    required this.contactEmail,
    required this.rules,
    required this.startingPriceInPaise,
    required this.indoorOutdoor,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isAvailable => true;
}
