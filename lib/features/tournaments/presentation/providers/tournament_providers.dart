import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../matches/domain/entities/sports_match.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../data/datasources/tournament_local_data_source.dart';
import '../../data/datasources/tournament_remote_data_source.dart';
import '../../data/repositories/tournament_repository_impl.dart';
import '../../domain/entities/match_official_assignment.dart';
import '../../domain/entities/points_table.dart';
import '../../domain/entities/reschedule_request.dart';
import '../../domain/entities/sports_team.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/entities/tournament_announcement.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../domain/entities/tournament_filter.dart';
import '../../domain/entities/tournament_registration.dart';
import '../../domain/entities/tournament_standing.dart';
import '../../domain/entities/tournament_stats_and_leaderboard.dart';
import '../../domain/repositories/tournament_repository.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

final tournamentLocalDataSourceProvider =
    Provider<TournamentLocalDataSource>((ref) {
  return TournamentLocalDataSource();
});

final tournamentRemoteDataSourceProvider =
    Provider<TournamentRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TournamentRemoteDataSourceImpl(apiClient);
});

final tournamentRepositoryProvider = Provider<TournamentRepository>((ref) {
  final remoteDataSource = ref.watch(tournamentRemoteDataSourceProvider);
  return TournamentRepositoryImpl.remote(remoteDataSource);
});

// Search, Filter & Sort Providers
final tournamentSearchQueryProvider = StateProvider<String>((ref) => '');
final tournamentFilterProvider =
    StateProvider<TournamentFilter>((ref) => const TournamentFilter());
final selectedTournamentLevelProvider =
    StateProvider<TournamentLevel?>((ref) => null);
final selectedParticipantTypeProvider =
    StateProvider<ParticipantType?>((ref) => null);
final tournamentSortOptionProvider = StateProvider<TournamentSortOption>(
    (ref) => TournamentSortOption.recommended);

// Filtered Tournaments Provider
final tournamentsListProvider = FutureProvider<List<Tournament>>((ref) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  final query = ref.watch(tournamentSearchQueryProvider);
  final filter = ref.watch(tournamentFilterProvider);
  final level = ref.watch(selectedTournamentLevelProvider);
  final participantType = ref.watch(selectedParticipantTypeProvider);
  final sortOption = ref.watch(tournamentSortOptionProvider);
  final locationAsync = ref.watch(locationProvider);

  final updatedFilter = filter.copyWith(searchQuery: query);

  final userLat = locationAsync.asData?.value.latitude;
  final userLng = locationAsync.asData?.value.longitude;

  return repository.getTournaments(
    filter: updatedFilter,
    level: level,
    participantType: participantType,
    sortOption: sortOption,
    userLat: userLat,
    userLng: userLng,
  );
});

// Tournament Details Provider
final tournamentDetailsProvider =
    FutureProvider.autoDispose.family<Tournament?, String>((ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getTournamentById(tournamentId);
});

// Tournament Fixtures Provider
final tournamentFixturesProvider =
    FutureProvider.family<List<SportsMatch>, String>((ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getTournamentFixtures(tournamentId);
});

// Tournament Standings Provider
final tournamentStandingsProvider =
    FutureProvider.family<List<TournamentStanding>, String>(
        (ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getTournamentStandings(tournamentId);
});

// Points Table Provider
final pointsTableProvider =
    FutureProvider.family<PointsTable, String>((ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getPointsTable(tournamentId);
});

// Leaderboard Provider
final tournamentLeaderboardProvider =
    FutureProvider.family<TournamentLeaderboard, String>(
        (ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getLeaderboard(tournamentId);
});

// Player Stats Provider
final tournamentPlayerStatsProvider =
    FutureProvider.family<List<TournamentPlayerStat>, String>(
        (ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getPlayerStats(tournamentId);
});

// Reschedule Requests Provider
final rescheduleRequestsProvider =
    FutureProvider.family<List<RescheduleRequest>, String>(
        (ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getRescheduleRequests(tournamentId);
});

// Match Officials Provider
final matchOfficialsProvider =
    FutureProvider.family<List<MatchOfficialAssignment>, String>(
        (ref, matchId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getMatchOfficialsForMatch(matchId);
});

// Tournament Teams Provider
final tournamentTeamsProvider =
    FutureProvider.family<List<SportsTeam>, String>((ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getTournamentTeams(tournamentId);
});

// Team Details Provider
final teamDetailsProvider =
    FutureProvider.family<SportsTeam?, String>((ref, teamId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getTeamById(teamId);
});

// Tournament Announcements Provider
final tournamentAnnouncementsProvider =
    FutureProvider.family<List<TournamentAnnouncement>, String>(
        (ref, tournamentId) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  return repository.getTournamentAnnouncements(tournamentId);
});

// Followed Tournaments State Notifier
class FollowedTournamentsNotifier extends StateNotifier<List<String>> {
  final TournamentRepository _repository;
  final String _userId;

  FollowedTournamentsNotifier(this._repository, this._userId) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _repository.getFollowedTournamentIds(userId: _userId);
  }

  Future<void> toggleFollow(String tournamentId) async {
    final isFollowed = state.contains(tournamentId);
    if (isFollowed) {
      await _repository.unfollowTournament(
          userId: _userId, tournamentId: tournamentId);
      state = state.where((id) => id != tournamentId).toList();
    } else {
      await _repository.followTournament(
          userId: _userId, tournamentId: tournamentId);
      state = [...state, tournamentId];
    }
  }
}

final followedTournamentsProvider =
    StateNotifierProvider<FollowedTournamentsNotifier, List<String>>((ref) {
  final repository = ref.watch(tournamentRepositoryProvider);
  return FollowedTournamentsNotifier(repository, 'current_user_id');
});

// Approved Teams & Tournament Registrations Providers
final approvedTeamsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, tournamentId) async {
  final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);
  return remoteDs.getApprovedTeams(tournamentId);
});

final tournamentRegistrationsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, tournamentId) async {
  final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);
  final regs = await remoteDs.getOrganizerPendingRegistrations();
  return regs.where((r) => r['tournamentId'] == tournamentId).toList();
});

// My Registrations Provider
final myRegistrationsProvider =
    FutureProvider<List<TournamentRegistration>>((ref) async {
  final repository = ref.watch(tournamentRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  if (user == null || user.id.isEmpty) return [];
  return repository.getMyRegistrations(userId: user.id);
});
