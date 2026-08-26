import '../../../matches/domain/entities/sports_match.dart';
import '../entities/sports_team.dart';
import '../entities/tournament.dart';
import '../entities/tournament_announcement.dart';
import '../entities/tournament_enums.dart';
import '../entities/tournament_filter.dart';
import '../entities/tournament_registration.dart';
import '../entities/tournament_standing.dart';

abstract class TournamentRepository {
  Future<List<Tournament>> getTournaments({
    TournamentFilter? filter,
    TournamentSortOption sortOption = TournamentSortOption.recommended,
    double? userLat,
    double? userLng,
  });

  Future<Tournament?> getTournamentById(String id);
  Future<List<SportsMatch>> getTournamentFixtures(String tournamentId);
  Future<List<TournamentStanding>> getTournamentStandings(String tournamentId);
  Future<List<SportsTeam>> getTournamentTeams(String tournamentId);
  Future<SportsTeam?> getTeamById(String teamId);
  Future<List<TournamentAnnouncement>> getTournamentAnnouncements(
      String tournamentId);

  Future<TournamentRegistration> registerTournament({
    required String tournamentId,
    required String userId,
    String? teamId,
    required RegistrationType registrationType,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
  });

  Future<List<TournamentRegistration>> getMyRegistrations(
      {required String userId});
  Future<bool> followTournament(
      {required String userId, required String tournamentId});
  Future<bool> unfollowTournament(
      {required String userId, required String tournamentId});
  Future<bool> isTournamentFollowed(
      {required String userId, required String tournamentId});
  Future<List<String>> getFollowedTournamentIds({required String userId});
}
