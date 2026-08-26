import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/matches/data/datasources/match_local_data_source.dart';
import 'package:sports_platform/features/matches/data/repositories/match_repository_impl.dart';
import 'package:sports_platform/features/tournaments/data/datasources/tournament_local_data_source.dart';
import 'package:sports_platform/features/tournaments/data/repositories/tournament_repository_impl.dart';

void main() {
  group('Follow Match & Follow Tournament State Tests', () {
    late MatchLocalDataSource matchDataSource;
    late MatchRepositoryImpl matchRepo;
    late TournamentLocalDataSource tournDataSource;
    late TournamentRepositoryImpl tournRepo;

    setUp(() {
      matchDataSource = MatchLocalDataSource();
      matchRepo = MatchRepositoryImpl(matchDataSource);
      tournDataSource = TournamentLocalDataSource();
      tournRepo = TournamentRepositoryImpl(tournDataSource, matchDataSource);
    });

    test('followMatch and unfollowMatch toggle state correctly', () async {
      const userId = 'user_101';
      const matchId = 'match_1';

      expect(await matchRepo.isMatchFollowed(userId: userId, matchId: matchId),
          isFalse);

      await matchRepo.followMatch(userId: userId, matchId: matchId);
      expect(await matchRepo.isMatchFollowed(userId: userId, matchId: matchId),
          isTrue);

      final followedIds = await matchRepo.getFollowedMatchIds(userId: userId);
      expect(followedIds.contains(matchId), isTrue);

      await matchRepo.unfollowMatch(userId: userId, matchId: matchId);
      expect(await matchRepo.isMatchFollowed(userId: userId, matchId: matchId),
          isFalse);
    });

    test('followTournament and unfollowTournament toggle state correctly',
        () async {
      const userId = 'user_101';
      const tournamentId = 'tourn_1';

      expect(
          await tournRepo.isTournamentFollowed(
              userId: userId, tournamentId: tournamentId),
          isFalse);

      await tournRepo.followTournament(
          userId: userId, tournamentId: tournamentId);
      expect(
          await tournRepo.isTournamentFollowed(
              userId: userId, tournamentId: tournamentId),
          isTrue);

      final followedIds =
          await tournRepo.getFollowedTournamentIds(userId: userId);
      expect(followedIds.contains(tournamentId), isTrue);

      await tournRepo.unfollowTournament(
          userId: userId, tournamentId: tournamentId);
      expect(
          await tournRepo.isTournamentFollowed(
              userId: userId, tournamentId: tournamentId),
          isFalse);
    });
  });
}
