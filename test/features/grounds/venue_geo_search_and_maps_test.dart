import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/data/datasources/venue_local_data_source.dart';
import 'package:sports_platform/features/grounds/data/repositories/mock_maps_service.dart';
import 'package:sports_platform/features/grounds/domain/entities/venue_profile.dart';

void main() {
  group('India-Wide Venue Geo-Search & MapsService Tests', () {
    late VenueLocalDataSource dataSource;
    late MockMapsService mapsService;

    setUp(() {
      dataSource = VenueLocalDataSource();
      mapsService = MockMapsService();
    });

    test('searchVenues filters by city and state across India', () async {
      final jaipurVenues = await dataSource.searchVenues(city: 'Jaipur');
      expect(jaipurVenues.length, equals(1));
      expect(jaipurVenues.first.state, equals('Rajasthan'));

      final delhiVenues = await dataSource.searchVenues(city: 'Delhi');
      expect(delhiVenues.length, equals(1));
      expect(delhiVenues.first.state, equals('Delhi'));
    });

    test('searchVenues filters by sport and indoor/outdoor environment',
        () async {
      final badmintonVenues = await dataSource.searchVenues(
        sport: 'Badminton',
        environment: VenueEnvironment.indoor,
      );

      expect(badmintonVenues.isNotEmpty, isTrue);
      expect(badmintonVenues.first.sports.contains('Badminton'), isTrue);
    });

    test(
        'getNearbyVenues calculates Haversine distance and filters within radius',
        () async {
      final nearby = await dataSource.getNearbyVenues(
        latitude: 26.8920,
        longitude: 75.8050,
        radiusKm: 10.0,
      );

      expect(nearby.length, equals(1));
      expect(nearby.first.venueId, equals('venue_101'));
    });

    test('MockMapsService returns directions URL and distance', () async {
      final directions = await mapsService.getDirections(
        originLat: 26.8920,
        originLng: 75.8050,
        destLat: 28.5510,
        destLng: 77.2180,
      );

      expect(directions.contains('https://maps.google.com'), isTrue);
    });
  });
}
