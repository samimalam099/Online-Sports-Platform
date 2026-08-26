class OperatingHours {
  final String day; // Monday, Tuesday, etc.
  final String openingTime; // 6:00 AM
  final String closingTime; // 9:00 PM
  final bool isClosed;

  const OperatingHours({
    required this.day,
    required this.openingTime,
    required this.closingTime,
    this.isClosed = false,
  });
}
