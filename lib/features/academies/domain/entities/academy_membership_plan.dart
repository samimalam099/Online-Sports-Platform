class MembershipBenefit {
  final String id;
  final String planId;
  final String
      type; // freeFacilityBooking, discountedBooking, priorityBooking, coachSession
  final double value; // e.g. 2 free hours/month or 20% discount
  final String rules;

  const MembershipBenefit({
    required this.id,
    required this.planId,
    required this.type,
    required this.value,
    required this.rules,
  });
}

class AcademyMembershipPlan {
  final String id;
  final String academyId;
  final String sportId;
  final String name;
  final String description;
  final String duration; // Monthly, Quarterly, Annual
  final int durationDays;
  final double price;
  final String currency;
  final List<String> accessRules;
  final List<MembershipBenefit> benefits;
  final String status;

  const AcademyMembershipPlan({
    required this.id,
    required this.academyId,
    required this.sportId,
    required this.name,
    required this.description,
    required this.duration,
    required this.durationDays,
    required this.price,
    this.currency = 'INR',
    this.accessRules = const [],
    this.benefits = const [],
    this.status = 'active',
  });

  bool get isActive => status == 'active';
}
