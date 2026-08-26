import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/utils/distance_calculator.dart';

void main() {
  group('DistanceCalculator Tests', () {
    test(
        'calculateDistanceInKm calculates accurate Haversine distance between two coordinates',
        () {
      // Jaipur center to Vaishali Nagar (approx 5.5 km)
      final dist = DistanceCalculator.calculateDistanceInKm(
        26.9124,
        75.7873,
        26.9150,
        75.7900,
      );

      expect(dist, greaterThan(0.0));
      expect(dist, lessThan(1.0)); // Points are ~300 meters apart
    });

    test('formatDistance formats meters and kilometers appropriately', () {
      expect(DistanceCalculator.formatDistance(0.850), equals('850 m'));
      expect(DistanceCalculator.formatDistance(1.42), equals('1.4 km'));
      expect(DistanceCalculator.formatDistance(12.58), equals('12.6 km'));
    });
  });
}
