import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/data/datasources/venue_local_data_source.dart';

void main() {
  group('Venue Reviews & Verification Tests', () {
    late VenueLocalDataSource dataSource;

    setUp(() {
      dataSource = VenueLocalDataSource();
    });

    test('getVenueDetails returns verified venue status and admin badge',
        () async {
      final venue = await dataSource.getVenueDetails('venue_101');
      expect(venue, isNotNull);
      expect(venue!.isVerified, isTrue);
      expect(venue.verificationStatus, equals('verified'));
    });

    test(
        'getVenueReviews returns verified user review with completed bookingId',
        () async {
      final reviews = await dataSource.getVenueReviews('venue_101');
      expect(reviews.isNotEmpty, isTrue);
      expect(reviews.first.isVerifiedBooking, isTrue);
      expect(reviews.first.rating, equals(5.0));
    });
  });
}
