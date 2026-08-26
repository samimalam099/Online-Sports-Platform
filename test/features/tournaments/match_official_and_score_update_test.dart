import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/tournaments/data/datasources/tournament_local_data_source.dart';

void main() {
  group('Match Official Scorer & Score Update Tests', () {
    late TournamentLocalDataSource dataSource;

    setUp(() {
      dataSource = TournamentLocalDataSource();
    });

    test('updateMatchScore allows authorized scorer to log official score',
        () async {
      final score = dataSource.updateMatchScore(
        matchId: 'match_101',
        sportId: 'cricket',
        homeScore: '185/4 (20.0)',
        awayScore: '180/8 (20.0)',
        officialId: 'official_1',
      );

      expect(score.homeScoreText, equals('185/4 (20.0)'));
      expect(score.awayScoreText, equals('180/8 (20.0)'));
    });
  });
}
