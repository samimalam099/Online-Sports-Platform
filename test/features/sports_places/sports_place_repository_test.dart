import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports_places/data/datasources/sports_place_local_data_source.dart';
import 'package:sports_platform/features/sports_places/data/repositories/sports_place_repository_impl.dart';
import 'package:sports_platform/features/sports_places/domain/entities/place_type.dart';

void main() {
  late SportsPlaceLocalDataSource localDataSource;
  late SportsPlaceRepositoryImpl repository;

  setUp(() {
    localDataSource = SportsPlaceLocalDataSourceImpl();
    repository = SportsPlaceRepositoryImpl(localDataSource: localDataSource);
  });

  group('SportsPlaceRepository Tests', () {
    test('getNearbyPlaces calculates distances and sorts results ascending',
        () async {
      final result = await repository.getNearbyPlaces(
        latitude: 26.9124,
        longitude: 75.7873,
        radiusKm: 25.0,
      );

      expect(result.isSuccess, isTrue);
      final places = result.dataOrNull!;
      expect(places, isNotEmpty);

      // Verify sorted order by distance
      for (var i = 0; i < places.length - 1; i++) {
        expect(places[i].distanceInKm!,
            lessThanOrEqualTo(places[i + 1].distanceInKm!));
      }
    });

    test('getNearbyPlaces filters by PlaceType', () async {
      final result = await repository.getNearbyPlaces(
        latitude: 26.9124,
        longitude: 75.7873,
        radiusKm: 25.0,
        placeType: PlaceType.academy,
      );

      expect(result.isSuccess, isTrue);
      final places = result.dataOrNull!;
      expect(places.every((p) => p.type == PlaceType.academy), isTrue);
    });

    test('getNearbyPlaces filters by Sport', () async {
      final result = await repository.getNearbyPlaces(
        latitude: 26.9124,
        longitude: 75.7873,
        radiusKm: 25.0,
        sport: 'Cricket',
      );

      expect(result.isSuccess, isTrue);
      final places = result.dataOrNull!;
      expect(
          places
              .every((p) => p.sports.any((s) => s.toLowerCase() == 'cricket')),
          isTrue);
    });

    test('getPlaceById fetches correct facility detail', () async {
      final result = await repository.getPlaceById('demo_academy_1');
      expect(result.isSuccess, isTrue);
      final place = result.dataOrNull;
      expect(place, isNotNull);
      expect(place!.name, equals('Demo Cricket Academy'));
    });
  });
}
