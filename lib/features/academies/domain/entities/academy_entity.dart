import 'academy_batch.dart';
import 'academy_review.dart';
import 'facility.dart';
import 'operating_hours.dart';
import 'pricing_plan.dart';

class AcademyEntity {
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
  final List<Facility> facilities;
  final List<String> coachNames;
  final List<AcademyBatch> batches;
  final List<AcademyPricingPlan> pricingPlans;
  final List<OperatingHours> operatingHours;
  final List<AcademyReview> reviews;
  final String contactPhone;
  final String? contactEmail;
  final String? website;
  final int establishedYear;
  final double startingPrice;
  final double? distanceInKm;

  const AcademyEntity({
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
    this.distanceInKm,
  });

  AcademyEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? coverImage,
    List<String>? gallery,
    bool? isVerified,
    double? rating,
    int? reviewCount,
    String? address,
    String? city,
    String? state,
    String? country,
    double? latitude,
    double? longitude,
    List<String>? sports,
    List<Facility>? facilities,
    List<String>? coachNames,
    List<AcademyBatch>? batches,
    List<AcademyPricingPlan>? pricingPlans,
    List<OperatingHours>? operatingHours,
    List<AcademyReview>? reviews,
    String? contactPhone,
    String? contactEmail,
    String? website,
    int? establishedYear,
    double? startingPrice,
    double? distanceInKm,
  }) {
    return AcademyEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      gallery: gallery ?? this.gallery,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      sports: sports ?? this.sports,
      facilities: facilities ?? this.facilities,
      coachNames: coachNames ?? this.coachNames,
      batches: batches ?? this.batches,
      pricingPlans: pricingPlans ?? this.pricingPlans,
      operatingHours: operatingHours ?? this.operatingHours,
      reviews: reviews ?? this.reviews,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      website: website ?? this.website,
      establishedYear: establishedYear ?? this.establishedYear,
      startingPrice: startingPrice ?? this.startingPrice,
      distanceInKm: distanceInKm ?? this.distanceInKm,
    );
  }
}
