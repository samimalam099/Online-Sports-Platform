class LocationResult {
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime timestamp;
  final bool isMock;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    this.accuracy = 0.0,
    required this.timestamp,
    this.isMock = true,
  });
}
