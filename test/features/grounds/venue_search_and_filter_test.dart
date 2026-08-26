import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/data/datasources/ground_local_data_source.dart';
import 'package:sports_platform/features/grounds/data/repositories/venue_repository_impl.dart';
import 'package:sports_platform/features/grounds/domain/entities/ground_enums.dart';
import 'package:sports_platform/features/grounds/domain/entities/venue_filter.dart';

void main() {
  late GroundLocalDataSource dataSource;
  late VenueRepositoryImpl repository;

  setUp(() {
    dataSource = GroundLocalDataSource();
    repository = VenueRepositoryImpl(dataSource);
  });

  group('VenueRepository Search & Filter Tests', () {
    test('getVenues returns full venue list when filter is null', () async {
      final venues = await repository.getVenues();
      expect(venues.length, greaterThanOrEqualTo(5));
    });

    test('getVenues filters by searchQuery case-insensitively', () async {
      final queryBadminton = await repository.getVenues(
        filter: const VenueFilter(searchQuery: 'badminton'),
      );
      expect(
          queryBadminton.any((v) =>
              v.name.contains('Demo Sports Arena') || v.name.contains('Smash')),
          isTrue);

      final queryCity = await repository.getVenues(
        filter: const VenueFilter(searchQuery: 'Delhi'),
      );
      expect(
          queryCity.every((v) =>
              v.city == 'Delhi' ||
              v.address.contains('Delhi') ||
              v.name.contains('Delhi')),
          isTrue);
    });

    test('getVenues filters by Sport ID', () async {
      final footballVenues = await repository.getVenues(
        filter: const VenueFilter(sportId: 'football'),
      );
      expect(
          footballVenues.every((v) => v.sports.contains('football')), isTrue);
    });

    test('getVenues filters by IndoorOutdoorType', () async {
      final indoorOnly = await repository.getVenues(
        filter: const VenueFilter(indoorOutdoor: IndoorOutdoorType.indoor),
      );
      expect(
          indoorOnly.every((v) =>
              v.indoorOutdoor == IndoorOutdoorType.indoor ||
              v.indoorOutdoor == IndoorOutdoorType.both),
          isTrue);
    });

    test('getVenues filters by onlyVerified status', () async {
      final verifiedOnly = await repository.getVenues(
        filter: const VenueFilter(onlyVerified: true),
      );
      expect(verifiedOnly.every((v) => v.isVerified), isTrue);
    });

    test('getVenues sorts by Lowest Price ascending', () async {
      final sorted = await repository.getVenues(
        sortOption: VenueSortOption.lowestPrice,
      );
      for (int i = 0; i < sorted.length - 1; i++) {
        expect(
            sorted[i].startingPriceInPaise <=
                sorted[i + 1].startingPriceInPaise,
            isTrue);
      }
    });

    test('getVenues sorts by Highest Rated descending', () async {
      final sorted = await repository.getVenues(
        sortOption: VenueSortOption.highestRated,
      );
      for (int i = 0; i < sorted.length - 1; i++) {
        expect(sorted[i].rating >= sorted[i + 1].rating, isTrue);
      }
    });

    test('getVenueById returns correct venue', () async {
      final venue = await repository.getVenueById('venue_1');
      expect(venue, isNotNull);
      expect(venue!.name, 'Demo Sports Arena');
    });
  });
}
