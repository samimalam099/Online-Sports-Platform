import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/academy_repository_impl.dart';
import 'package:sports_platform/features/academies/domain/entities/academy_sort_option.dart';

void main() {
  late AcademyLocalDataSource localDataSource;
  late AcademyRepositoryImpl repository;

  setUp(() {
    localDataSource = AcademyLocalDataSourceImpl();
    repository = AcademyRepositoryImpl(localDataSource: localDataSource);
  });

  group('AcademyRepository Search, Filter, and Sorting Tests', () {
    test('getAcademies returns list of academies sorted by recommended',
        () async {
      final result = await repository.getAcademies();
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      expect(list, isNotEmpty);
    });

    test('getAcademies filters by Sport', () async {
      final result = await repository.getAcademies(sport: 'Cricket');
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      expect(
          list.every((a) => a.sports.any((s) => s.toLowerCase() == 'cricket')),
          isTrue);
    });

    test('getAcademies filters by verified status', () async {
      final result = await repository.getAcademies(verifiedOnly: true);
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      expect(list.every((a) => a.isVerified), isTrue);
    });

    test('getAcademies sorts by Lowest Price ascending', () async {
      final result = await repository.getAcademies(
          sortOption: AcademySortOption.lowestPrice);
      expect(result.isSuccess, isTrue);
      final list = result.dataOrNull!;
      for (var i = 0; i < list.length - 1; i++) {
        expect(list[i].startingPrice,
            lessThanOrEqualTo(list[i + 1].startingPrice));
      }
    });

    test('getAcademyById fetches academy details by ID', () async {
      final result = await repository.getAcademyById('demo_academy_cricket_1');
      expect(result.isSuccess, isTrue);
      final academy = result.dataOrNull;
      expect(academy, isNotNull);
      expect(academy!.name, equals('Demo Royal Cricket Academy'));
    });
  });
}
