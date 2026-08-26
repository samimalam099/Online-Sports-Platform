import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/matches/data/datasources/match_local_data_source.dart';
import 'package:sports_platform/features/tournaments/data/datasources/tournament_local_data_source.dart';
import 'package:sports_platform/features/tournaments/data/repositories/tournament_repository_impl.dart';
import 'package:sports_platform/features/tournaments/domain/entities/tournament_enums.dart';
import 'package:sports_platform/features/tournaments/domain/entities/tournament_filter.dart';

void main() {
  group('TournamentRepository Search & Filter Tests', () {
    late TournamentLocalDataSource dataSource;
    late MatchLocalDataSource matchDataSource;
    late TournamentRepositoryImpl repository;

    setUp(() {
      dataSource = TournamentLocalDataSource();
      matchDataSource = MatchLocalDataSource();
      repository = TournamentRepositoryImpl(dataSource, matchDataSource);
    });

    test('getTournaments returns full list when filter is null', () async {
      final tournaments = await repository.getTournaments();
      expect(tournaments.length, greaterThanOrEqualTo(3));
    });

    test('getTournaments filters by searchQuery', () async {
      const filter = TournamentFilter(searchQuery: 'jaipur');
      final tournaments = await repository.getTournaments(filter: filter);
      expect(tournaments.length, equals(1));
      expect(tournaments.first.name, equals('Jaipur Local Cricket Cup'));
    });

    test('getTournaments filters by sportId', () async {
      const filter = TournamentFilter(sportId: 'cricket');
      final tournaments = await repository.getTournaments(filter: filter);
      expect(tournaments.every((t) => t.sportId == 'cricket'), isTrue);
    });

    test('getTournaments filters by status', () async {
      const filter = TournamentFilter(status: TournamentStatus.completed);
      final tournaments = await repository.getTournaments(filter: filter);
      expect(tournaments.every((t) => t.status == TournamentStatus.completed),
          isTrue);
    });

    test('getTournamentById returns correct tournament', () async {
      final tourn = await repository.getTournamentById('tourn_1');
      expect(tourn, isNotNull);
      expect(tourn!.name, equals('Jaipur Local Cricket Cup'));
    });
  });
}
