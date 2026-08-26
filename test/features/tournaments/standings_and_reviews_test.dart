import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/tournaments/data/datasources/tournament_local_data_source.dart';

void main() {
  group('Standings, Points Table & Verified Reviews Tests', () {
    late TournamentLocalDataSource dataSource;

    setUp(() {
      dataSource = TournamentLocalDataSource();
    });

    test('getCompetitionStandings returns calculated rank and points table',
        () async {
      final standings = dataSource.getCompetitionStandings('tourn_1');

      expect(standings.length, equals(2));
      expect(standings.first.rank, equals(1));
      expect(standings.first.points, equals(9));
    });

    test('getTournamentReviews returns verified participant reviews', () async {
      final reviews = dataSource.getTournamentReviews('tourn_1');

      expect(reviews.isNotEmpty, isTrue);
      expect(reviews.first.isVerifiedParticipant, isTrue);
      expect(reviews.first.rating, equals(5.0));
    });
  });
}
