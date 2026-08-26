import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/matches/data/datasources/match_local_data_source.dart';
import 'package:sports_platform/features/matches/data/repositories/match_repository_impl.dart';
import 'package:sports_platform/features/matches/domain/entities/match_enums.dart';
import 'package:sports_platform/features/matches/domain/entities/match_filter.dart';

void main() {
  group('MatchRepository Search & Filter Tests', () {
    late MatchLocalDataSource dataSource;
    late MatchRepositoryImpl repository;

    setUp(() {
      dataSource = MatchLocalDataSource();
      repository = MatchRepositoryImpl(dataSource);
    });

    test('getMatches returns full list when filter is null', () async {
      final matches = await repository.getMatches();
      expect(matches.length, greaterThanOrEqualTo(4));
    });

    test('getMatches filters by searchQuery case-insensitively', () async {
      const filter = MatchFilter(searchQuery: 'warriors');
      final matches = await repository.getMatches(filter: filter);
      expect(matches.length, equals(1));
      expect(matches.first.teamAName, equals('Demo Warriors'));
    });

    test('getMatches filters by sportId', () async {
      const filter = MatchFilter(sportId: 'football');
      final matches = await repository.getMatches(filter: filter);
      expect(matches.every((m) => m.sportId == 'football'), isTrue);
    });

    test('getMatches filters by status', () async {
      const filter = MatchFilter(status: MatchStatus.live);
      final matches = await repository.getMatches(filter: filter);
      expect(matches.every((m) => m.status == MatchStatus.live), isTrue);
    });

    test('getMatchById returns correct match', () async {
      final match = await repository.getMatchById('match_1');
      expect(match, isNotNull);
      expect(match!.teamAName, equals('Demo Warriors'));
    });
  });
}
