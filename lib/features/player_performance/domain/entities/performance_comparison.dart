class PerformanceComparison {
  final String metricName;
  final double previousValue;
  final double currentValue;
  final String unit;
  final double changePercentage;
  final String periodLabel; // e.g. "Last 30 Days"

  const PerformanceComparison({
    required this.metricName,
    required this.previousValue,
    required this.currentValue,
    required this.unit,
    required this.changePercentage,
    required this.periodLabel,
  });

  bool get isImprovement => changePercentage >= 0;
}
