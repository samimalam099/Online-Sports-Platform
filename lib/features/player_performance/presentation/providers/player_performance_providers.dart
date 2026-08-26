import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/player_performance_local_data_source.dart';
import '../../data/repositories/mock_video_storage_repository.dart';
import '../../domain/entities/performance_comparison.dart';
import '../../domain/entities/performance_metric.dart';
import '../../domain/entities/player_goal.dart';
import '../../domain/entities/player_performance_profile.dart';
import '../../domain/entities/player_performance_report.dart';
import '../../domain/entities/player_record.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/training_session.dart';
import '../../domain/entities/video_analysis_intelligence.dart';

final playerPerformanceDataSourceProvider =
    Provider<PlayerPerformanceLocalDataSource>((ref) {
  return PlayerPerformanceLocalDataSource();
});

final videoStorageRepositoryProvider =
    Provider<MockVideoStorageRepository>((ref) {
  return MockVideoStorageRepository();
});

final activePlayerIdProvider = StateProvider<String>((ref) => 'usr_101');

final playerPerformanceProfileProvider =
    FutureProvider<PlayerPerformanceProfile>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getProfile(playerId);
});

final performanceMetricsProvider =
    FutureProvider<List<PerformanceMetric>>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getMetrics(playerId);
});

final playerGoalsProvider = FutureProvider<List<PlayerGoal>>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getGoals(playerId);
});

final trainingHistoryProvider =
    FutureProvider<List<TrainingSession>>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getTrainingHistory(playerId);
});

final playerVideosProvider = FutureProvider<List<PlayerVideo>>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getVideos(playerId);
});

final videoAnalysisDetailProvider =
    FutureProvider.family<VideoAnalysis?, String>((ref, videoId) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  return dataSource.getAnalysisForVideo(videoId);
});

final performanceComparisonProvider =
    FutureProvider<List<PerformanceComparison>>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getPerformanceComparison(playerId);
});

final playerPersonalRecordsProvider =
    FutureProvider<List<PlayerRecord>>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getPersonalRecords(playerId);
});

final playerPerformanceReportProvider =
    FutureProvider<PlayerPerformanceReport>((ref) async {
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  final playerId = ref.watch(activePlayerIdProvider);
  return dataSource.getPerformanceReport(playerId);
});
