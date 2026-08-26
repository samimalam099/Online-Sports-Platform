import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/data/datasources/venue_local_data_source.dart';

void main() {
  group('Venue Owner Dashboard & Analytics Tests', () {
    late VenueLocalDataSource dataSource;

    setUp(() {
      dataSource = VenueLocalDataSource();
    });

    test('getVenueOwnerProfile returns verified owner credentials', () async {
      final profile = await dataSource.getVenueOwnerProfile('owner_101');
      expect(profile.businessName, equals('Apex Sports Properties Pvt Ltd'));
      expect(profile.verificationStatus, equals('verified'));
    });

    test(
        'getVenueAnalytics returns occupancy rate, gross revenue, and popular hours',
        () async {
      final analytics = await dataSource.getVenueAnalytics('venue_101');
      expect(analytics.bookingsCount, equals(84));
      expect(analytics.occupancyRate, equals(0.88));
      expect(analytics.grossRevenue, equals(37800.0));
      expect(analytics.popularHours.contains('06:00 PM'), isTrue);
    });
  });
}
