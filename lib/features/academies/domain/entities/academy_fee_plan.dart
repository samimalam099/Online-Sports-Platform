enum FeeBillingPeriod {
  monthly,
  quarterly,
  halfYearly,
  yearly,
  sessionBased,
}

class AcademyFeePlan {
  final String id;
  final String academyId;
  final String sportId;
  final String? batchId;
  final String name;
  final double amount;
  final String currency;
  final FeeBillingPeriod billingPeriod;
  final String description;
  final String status;

  const AcademyFeePlan({
    required this.id,
    required this.academyId,
    required this.sportId,
    this.batchId,
    required this.name,
    required this.amount,
    this.currency = 'INR',
    required this.billingPeriod,
    required this.description,
    this.status = 'active',
  });
}
