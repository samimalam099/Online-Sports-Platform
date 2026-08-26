import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/tournament_local_data_source.dart';
import '../../domain/entities/fixture.dart';
import '../../domain/entities/match_score.dart';
import '../../domain/entities/standing.dart';
import '../../domain/entities/team_invitation.dart';
import '../../domain/entities/tournament_organizer_profile.dart';
import '../../domain/entities/tournament_review.dart';

final tournamentDataSourceProvider = Provider<TournamentLocalDataSource>((ref) {
  return TournamentLocalDataSource();
});

final activePlayerIdProvider = StateProvider<String>((ref) => 'usr_101');
final activeOrganizerIdProvider = StateProvider<String>((ref) => 'org_1');

final teamInvitationsProvider =
    FutureProvider.family<List<TeamInvitation>, String>((ref, playerId) async {
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getTeamInvitations(playerId);
});

final competitionFixturesProvider =
    FutureProvider.family<List<Fixture>, String>((ref, competitionId) async {
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getCompetitionFixtures(competitionId);
});

final competitionStandingsProvider =
    FutureProvider.family<List<Standing>, String>((ref, competitionId) async {
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getCompetitionStandings(competitionId);
});

final organizerProfileProvider =
    FutureProvider.family<TournamentOrganizerProfile, String>(
        (ref, organizerId) async {
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getOrganizerProfile(organizerId);
});

final tournamentReviewsProvider =
    FutureProvider.family<List<TournamentReview>, String>(
        (ref, competitionId) async {
  final dataSource = ref.watch(tournamentDataSourceProvider);
  return dataSource.getTournamentReviews(competitionId);
});
