import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports/data/datasources/sports_local_data_source.dart';
import 'package:sports_platform/features/sports/data/repositories/sports_repository_impl.dart';
import 'package:sports_platform/features/sports/domain/entities/sport_category.dart';

void main() {
  late SportsLocalDataSource localDataSource;
  late SportsRepositoryImpl repository;

  setUp(() {
    localDataSource = SportsLocalDataSourceImpl();
    repository = SportsRepositoryImpl(localDataSource: localDataSource);
  });

  group('Sports Repository Search and Filter Tests', () {
    test('getAllSports returns list of 11 sports', () async {
      final result = await repository.getAllSports();
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull!.length, greaterThanOrEqualTo(11));
    });

    test('getPopularSports returns popular sports only', () async {
      final result = await repository.getPopularSports();
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      expect(list.every((s) => s.isPopular), isTrue);
    });

    test('searchSports handles case-insensitive partial match "cric"',
        () async {
      final result = await repository.searchSports('cric');
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      expect(list.any((s) => s.name == 'Cricket'), isTrue);
    });

    test('searchSports handles case-insensitive partial match "bad"', () async {
      final result = await repository.searchSports('bad');
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      expect(list.any((s) => s.name == 'Badminton'), isTrue);
    });

    test('filterSports returns indoor sports when INDOOR category is selected',
        () async {
      final result = await repository.filterSports(SportCategory.indoor);
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      expect(list.every((s) => s.categories.contains(SportCategory.indoor)),
          isTrue);
    });

    test('getSportById returns correct sport by slug', () async {
      final result = await repository.getSportById('cricket');
      expect(result.isSuccess, isTrue);
      final sport = result.dataOrNull;
      expect(sport, isNotNull);
      expect(sport!.name, equals('Cricket'));
    });
  });
}
