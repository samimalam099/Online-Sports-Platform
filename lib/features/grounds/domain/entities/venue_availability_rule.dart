class VenueAvailabilityRule {
  final String venueId;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final double defaultPrice;
  final String status;

  const VenueAvailabilityRule({
    required this.venueId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.defaultPrice,
    this.status = 'active',
  });
}
