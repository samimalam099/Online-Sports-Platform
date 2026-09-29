import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/coach_dashboard_models.dart';
import 'coach_providers.dart';

final coachDashboardStatsProvider = FutureProvider<CoachDashboardStats>((ref) async {
  final ds = ref.watch(coachRemoteDataSourceProvider);
  return ds.getCoachDashboardStats();
});

final coachRequestsProvider = FutureProvider<List<CoachRequestItem>>((ref) async {
  final ds = ref.watch(coachRemoteDataSourceProvider);
  return ds.getCoachRequests();
});

final coachPlayersProvider = FutureProvider<List<CoachPlayerItem>>((ref) async {
  final ds = ref.watch(coachRemoteDataSourceProvider);
  return ds.getCoachPlayers();
});

final coachSessionsProvider = FutureProvider<List<CoachSessionItem>>((ref) async {
  final ds = ref.watch(coachRemoteDataSourceProvider);
  return ds.getCoachSessions();
});

final coachPlansProvider = FutureProvider<List<CoachPlanItem>>((ref) async {
  final ds = ref.watch(coachRemoteDataSourceProvider);
  return ds.getCoachPlans();
});

final playerPerformanceHistoryProvider =
    FutureProvider.family<List<PerformanceRecordItem>, String>((ref, playerId) async {
  final ds = ref.watch(coachRemoteDataSourceProvider);
  return ds.getPlayerPerformanceHistory(playerId);
});
