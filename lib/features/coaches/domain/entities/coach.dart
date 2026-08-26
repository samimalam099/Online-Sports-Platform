import 'coach_academy_association.dart';
import 'coach_enums.dart';
import 'coach_experience.dart';
import 'coach_pricing_plan.dart';
import 'coach_qualification.dart';
import 'coach_verification.dart';

class Coach {
  final String id;
  final String name;
  final String profileImage;
  final String bio;
  final String coachingPhilosophy;
  final List<String> sports;
  final List<String> specializations;
  final int experienceYears;
  final List<SkillLevel> skillLevels;
  final List<String> languages;
  final List<CoachingType> coachingTypes;
  final double rating;
  final int reviewCount;
  final VerificationStatus verificationStatus;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final List<String> serviceAreas;
  final List<CoachQualification> qualifications;
  final List<CoachExperience> experiences;
  final List<CoachAcademyAssociation> academyAssociations;
  final List<CoachPricingPlan> pricingPlans;
  final List<CoachVerification> verifications;
  final int startingPriceInPaise;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Coach({
    required this.id,
    required this.name,
    required this.profileImage,
    required this.bio,
    required this.coachingPhilosophy,
    required this.sports,
    required this.specializations,
    required this.experienceYears,
    required this.skillLevels,
    required this.languages,
    required this.coachingTypes,
    required this.rating,
    required this.reviewCount,
    required this.verificationStatus,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.serviceAreas,
    required this.qualifications,
    required this.experiences,
    required this.academyAssociations,
    required this.pricingPlans,
    required this.verifications,
    required this.startingPriceInPaise,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isVerified => verificationStatus == VerificationStatus.verified;
}
