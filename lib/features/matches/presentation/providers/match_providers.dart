import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/services/realtime_service.dart';
import '../../../sports/presentation/providers/location_provider.dart';
import '../../data/datasources/match_local_data_source.dart';
import '../../data/datasources/match_remote_data_source.dart';
import '../../data/repositories/match_repository_impl.dart';
import '../../domain/entities/match_enums.dart';
import '../../domain/entities/match_filter.dart';
import '../../domain/entities/sports_match.dart';
import '../../domain/repositories/match_repository.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';

final matchLocalDataSourceProvider = Provider<MatchLocalDataSource>((ref) {
  return MatchLocalDataSource();
});

final matchRemoteDataSourceProvider = Provider<MatchRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MatchRemoteDataSourceImpl(apiClient);
});

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  final remote = ref.watch(matchRemoteDataSourceProvider);
  return MatchRepositoryImpl.remote(remote);
});

final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final service = MockRealtimeService();
  service.connect();
  ref.onDispose(() => service.disconnect());
  return service;
});

// Search & Filter Providers
final matchSearchQueryProvider = StateProvider<String>((ref) => '');
final matchFilterProvider =
    StateProvider<MatchFilter>((ref) => const MatchFilter());
final matchFilterScopeProvider =
    StateProvider<MatchFilterScope>((ref) => MatchFilterScope.nearby);

// Filtered Matches Provider
final matchesListProvider = FutureProvider<List<SportsMatch>>((ref) async {
  final repository = ref.watch(matchRepositoryProvider);
  final query = ref.watch(matchSearchQueryProvider);
  final filter = ref.watch(matchFilterProvider);
  final scope = ref.watch(matchFilterScopeProvider);
  final locationAsync = ref.watch(locationProvider);

  final updatedFilter = filter.copyWith(
    searchQuery: query,
    scope: scope,
  );

  final userLat = locationAsync.asData?.value.latitude;
  final userLng = locationAsync.asData?.value.longitude;

  return repository.getMatches(
    filter: updatedFilter,
    userLat: userLat,
    userLng: userLng,
  );
});

// Match Details Provider
final matchDetailsProvider =
    FutureProvider.family<SportsMatch?, String>((ref, matchId) async {
  final repository = ref.watch(matchRepositoryProvider);
  return repository.getMatchById(matchId);
});

// Full Match Scorecard Provider
final matchScorecardProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, matchId) async {
  final tournamentRemoteDS = ref.watch(tournamentRemoteDataSourceProvider);
  return tournamentRemoteDS.getLiveScorecard(matchId);
});

// Live Match Realtime Stream Provider
final liveMatchStreamProvider =
    StreamProvider.family<LiveMatchUpdate, String>((ref, matchId) {
  final realtimeService = ref.watch(realtimeServiceProvider);
  return realtimeService.matchStream(matchId);
});

// Followed Matches State Notifier
class FollowedMatchesNotifier extends StateNotifier<List<String>> {
  final MatchRepository _repository;
  final String _userId;

  FollowedMatchesNotifier(this._repository, this._userId) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _repository.getFollowedMatchIds(userId: _userId);
  }

  Future<void> toggleFollow(String matchId) async {
    final isFollowed = state.contains(matchId);
    if (isFollowed) {
      await _repository.unfollowMatch(userId: _userId, matchId: matchId);
      state = state.where((id) => id != matchId).toList();
    } else {
      await _repository.followMatch(userId: _userId, matchId: matchId);
      state = [...state, matchId];
    }
  }
}

final followedMatchesProvider =
    StateNotifierProvider<FollowedMatchesNotifier, List<String>>((ref) {
  final repository = ref.watch(matchRepositoryProvider);
  return FollowedMatchesNotifier(repository, 'current_user_id');
});
