enum PricingRuleType {
  peakHours,
  offPeak,
  weekend,
  holiday,
}

class VenuePricingRule {
  final String venueId;
  final PricingRuleType ruleType;
  final String startTime;
  final String endTime;
  final String dayOfWeek;
  final double price;

  const VenuePricingRule({
    required this.venueId,
    required this.ruleType,
    required this.startTime,
    required this.endTime,
    required this.dayOfWeek,
    required this.price,
  });
}
