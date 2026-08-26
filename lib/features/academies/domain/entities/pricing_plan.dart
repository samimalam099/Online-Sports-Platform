class AcademyPricingPlan {
  final String id;
  final String academyId;
  final String name; // Monthly, Quarterly, Half-Yearly, Yearly
  final String duration; // 1 Month, 3 Months, etc.
  final double price;
  final String currency;
  final String description;
  final List<String> benefits;
  final bool isActive;

  const AcademyPricingPlan({
    required this.id,
    required this.academyId,
    required this.name,
    required this.duration,
    required this.price,
    this.currency = '₹',
    required this.description,
    required this.benefits,
    this.isActive = true,
  });
}
