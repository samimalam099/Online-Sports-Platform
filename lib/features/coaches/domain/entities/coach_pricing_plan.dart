import 'coach_enums.dart';

class CoachPricingPlan {
  final String id;
  final String coachId;
  final CoachingType coachingType;
  final int durationInMinutes; // e.g. 60
  final int priceInPaise; // e.g. 80000 = ₹800
  final String currency; // "INR"
  final String description;
  final bool isActive;

  const CoachPricingPlan({
    required this.id,
    required this.coachId,
    required this.coachingType,
    required this.durationInMinutes,
    required this.priceInPaise,
    this.currency = 'INR',
    required this.description,
    this.isActive = true,
  });
}
