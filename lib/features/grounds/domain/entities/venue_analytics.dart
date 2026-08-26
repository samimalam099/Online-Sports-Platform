class VenueAnalytics {
  final int bookingsCount;
  final double occupancyRate; // 0.0 to 1.0
  final double grossRevenue;
  final String popularHours;
  final String popularSports;
  final double cancellationRate;
  final double averageRating;

  const VenueAnalytics({
    required this.bookingsCount,
    required this.occupancyRate,
    required this.grossRevenue,
    required this.popularHours,
    required this.popularSports,
    required this.cancellationRate,
    required this.averageRating,
  });
}
