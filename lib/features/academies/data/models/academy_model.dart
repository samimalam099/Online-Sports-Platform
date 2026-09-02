import '../../domain/entities/academy_batch.dart';
import '../../domain/entities/academy_entity.dart';
import '../../domain/entities/academy_review.dart';
import '../../domain/entities/facility.dart';
import '../../domain/entities/operating_hours.dart';
import '../../domain/entities/pricing_plan.dart';

class AcademyModel {
  final String id;
  final String name;
  final String description;
  final String coverImage;
  final List<String> gallery;
  final bool isVerified;
  final double rating;
  final int reviewCount;
  final String address;
  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final List<String> sports;
  final List<Map<String, dynamic>> facilities;
  final List<String> coachNames;
  final List<Map<String, dynamic>> batches;
  final List<Map<String, dynamic>> pricingPlans;
  final List<Map<String, dynamic>> operatingHours;
  final List<Map<String, dynamic>> reviews;
  final String contactPhone;
  final String? contactEmail;
  final String? website;
  final int establishedYear;
  final double startingPrice;

  const AcademyModel({
    required this.id,
    required this.name,
    required this.description,
    required this.coverImage,
    required this.gallery,
    this.isVerified = true,
    required this.rating,
    required this.reviewCount,
    required this.address,
    required this.city,
    required this.state,
    this.country = 'India',
    required this.latitude,
    required this.longitude,
    required this.sports,
    required this.facilities,
    required this.coachNames,
    required this.batches,
    required this.pricingPlans,
    required this.operatingHours,
    required this.reviews,
    required this.contactPhone,
    this.contactEmail,
    this.website,
    required this.establishedYear,
    required this.startingPrice,
  });

  factory AcademyModel.fromJson(Map<String, dynamic> json) {
    return AcademyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      coverImage: json['coverImage'] as String,
      gallery: (json['gallery'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isVerified: json['isVerified'] as bool? ?? true,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      country: json['country'] as String? ?? 'India',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      sports:
          (json['sports'] as List<dynamic>).map((e) => e.toString()).toList(),
      facilities:
          List<Map<String, dynamic>>.from(json['facilities'] as List? ?? []),
      coachNames: (json['coachNames'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      batches: List<Map<String, dynamic>>.from(json['batches'] as List? ?? []),
      pricingPlans:
          List<Map<String, dynamic>>.from(json['pricingPlans'] as List? ?? []),
      operatingHours: List<Map<String, dynamic>>.from(
          json['operatingHours'] as List? ?? []),
      reviews: List<Map<String, dynamic>>.from(json['reviews'] as List? ?? []),
      contactPhone: json['contactPhone'] as String,
      contactEmail: json['contactEmail'] as String?,
      website: json['website'] as String?,
      establishedYear: json['establishedYear'] as int? ?? 2018,
      startingPrice: (json['startingPrice'] as num).toDouble(),
    );
  }

  AcademyEntity toEntity({double? calculatedDistance}) {
    return AcademyEntity(
      id: id,
      name: name,
      description: description,
      coverImage: coverImage,
      gallery: gallery,
      isVerified: isVerified,
      rating: rating,
      reviewCount: reviewCount,
      address: address,
      city: city,
      state: state,
      country: country,
      latitude: latitude,
      longitude: longitude,
      sports: sports,
      facilities: facilities.map((f) {
        return Facility(
          id: f['id'] as String? ?? 'f1',
          name: f['name'] as String? ?? 'Facility',
          iconName: f['iconName'] as String? ?? 'check_circle',
          category: f['category'] as String? ?? 'Basic',
        );
      }).toList(),
      coachNames: coachNames,
      batches: batches.map((b) {
        return AcademyBatch(
          id: b['id'] as String? ?? 'b1',
          academyId: id,
          sportName: b['sportName'] as String? ?? sports.first,
          name: b['name'] as String? ?? 'General Batch',
          level: b['level'] as String? ?? 'Beginner',
          daysOfWeek: (b['days'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              ['Mon', 'Wed', 'Fri'],
          startTime: b['startTime'] as String? ?? '6:00 AM',
          endTime: b['endTime'] as String? ?? '7:30 AM',
          capacity: b['capacity'] as int? ?? 20,
          currentEnrollment: b['currentEnrollment'] as int? ?? 8,
          price: (b['price'] as num?)?.toDouble() ?? startingPrice,
          pricePeriod: b['pricePeriod'] as String? ?? 'month',
          coachName: b['coachName'] as String?,
        );
      }).toList(),
      pricingPlans: pricingPlans.map((p) {
        return AcademyPricingPlan(
          id: p['id'] as String? ?? 'p1',
          academyId: id,
          name: p['name'] as String? ?? 'Monthly Plan',
          duration: p['duration'] as String? ?? '1 Month',
          price: (p['price'] as num?)?.toDouble() ?? startingPrice,
          description:
              p['description'] as String? ?? 'Standard coaching membership',
          benefits: (p['benefits'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [],
        );
      }).toList(),
      operatingHours: operatingHours.map((o) {
        return OperatingHours(
          day: o['day'] as String? ?? 'Monday',
          openingTime: o['openingTime'] as String? ?? '6:00 AM',
          closingTime: o['closingTime'] as String? ?? '9:00 PM',
          isClosed: o['isClosed'] as bool? ?? false,
        );
      }).toList(),
      reviews: reviews.map((r) {
        return AcademyReview(
          id: r['id'] as String? ?? 'r1',
          academyId: id,
          userId: r['userId'] as String? ?? 'u1',
          userName: r['userName'] as String? ?? 'Sports Enthusiast',
          rating: (r['rating'] as num?)?.toDouble() ?? 5.0,
          comment: r['comment'] as String? ?? 'Great facilities!',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          isVerifiedBooking: r['isVerifiedBooking'] as bool? ?? true,
        );
      }).toList(),
      contactPhone: contactPhone,
      contactEmail: contactEmail,
      website: website,
      establishedYear: establishedYear,
      startingPrice: startingPrice,
      distanceInKm: calculatedDistance,
    );
  }
}
