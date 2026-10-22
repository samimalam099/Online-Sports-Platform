import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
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

final activePlayerIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id ?? '';
});

final playerPerformanceProfileProvider =
    FutureProvider<PlayerPerformanceProfile>((ref) async {
  final playerId = ref.watch(activePlayerIdProvider);
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/players/$playerId');
    final data = res is Map && res['data'] is Map ? res['data'] as Map : (res is Map ? res : {});
    if (data.isNotEmpty) {
      final sport = (data['preferredSport'] ?? 'Cricket').toString();
      final pos = (data['primaryPosition'] ?? 'All-rounder').toString();
      final exp = (data['experience'] as num?)?.toInt() ?? 3;
      return PlayerPerformanceProfile(
        id: (data['id'] ?? playerId).toString(),
        playerId: (data['userId'] ?? playerId).toString(),
        primarySport: sport,
        secondarySports: const [],
        skillLevel: 'intermediate',
        experienceYears: exp,
        preferredPosition: pos,
        goalsSummary: (data['bio'] ?? 'Dedicated athlete striving for excellence in sports').toString(),
        createdAt: DateTime.tryParse(data['createdAt']?.toString() ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(data['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      );
    }
  } catch (_) {}
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  return dataSource.getProfile(playerId);
});

final performanceMetricsProvider =
    FutureProvider<List<PerformanceMetric>>((ref) async {
  final playerId = ref.watch(activePlayerIdProvider);
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/players/$playerId/statistics');
    final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
    if (raw.isNotEmpty) {
      return raw.map((item) {
        final m = Map<String, dynamic>.from(item as Map);
        final sport = m['sport'] is Map ? m['sport'] as Map : {};
        return PerformanceMetric(
          id: (m['id'] ?? '').toString(),
          playerId: playerId,
          sportId: (m['sportId'] ?? sport['id'] ?? 'cricket').toString(),
          skillId: (m['skillId'] ?? 'skill_1').toString(),
          skillName: (m['metricName'] ?? m['key'] ?? sport['name'] ?? 'Overall Performance').toString(),
          value: (m['score'] as num?)?.toDouble() ?? ((m['value'] as num?)?.toDouble() ?? 80.0),
          unit: (m['unit'] ?? '%').toString(),
          source: MetricSource.match,
          recordedAt: DateTime.tryParse(m['updatedAt']?.toString() ?? m['createdAt']?.toString() ?? '') ?? DateTime.now(),
          reviewStatus: MetricReviewStatus.verified,
        );
      }).toList();
    }
  } catch (_) {}
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  return dataSource.getMetrics(playerId);
});

final playerGoalsProvider = FutureProvider<List<PlayerGoal>>((ref) async {
  final playerId = ref.watch(activePlayerIdProvider);
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/players/$playerId/training-plans');
    final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
    if (raw.isNotEmpty) {
      return raw.map<PlayerGoal>((item) {
        final m = Map<String, dynamic>.from(item as Map);
        final coach = m['coach'] is Map ? m['coach'] as Map : {};
        final coachUser = coach['user'] is Map ? coach['user'] as Map : {};
        final coachName = coachUser['name']?.toString() ?? 'Coach';
        return PlayerGoal(
          id: (m['id'] ?? '').toString(),
          playerId: playerId,
          sportId: (m['sportId'] ?? 'cricket').toString(),
          title: (m['title'] ?? 'Training Goal').toString(),
          description: (m['instructions'] ?? m['description'] ?? 'Assigned by $coachName').toString(),
          targetMetric: 'Target Performance',
          targetValue: 100.0,
          currentValue: 65.0,
          unit: '%',
          deadline: DateTime.tryParse(m['endDate']?.toString() ?? '') ??
              DateTime.now().add(const Duration(days: 30)),
          createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
          status: GoalStatus.active,
        );
      }).toList();
    }
  } catch (_) {}
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  return dataSource.getGoals(playerId);
});

final trainingHistoryProvider =
    FutureProvider<List<TrainingSession>>((ref) async {
  final playerId = ref.watch(activePlayerIdProvider);
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/players/$playerId/training-sessions');
    final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
    if (raw.isNotEmpty) {
      return raw.map<TrainingSession>((item) {
        final m = Map<String, dynamic>.from(item as Map);
        final date = DateTime.tryParse(m['date']?.toString() ?? '') ?? DateTime.now();
        return TrainingSession(
          id: (m['id'] ?? '').toString(),
          playerId: playerId,
          coachId: m['coachId']?.toString(),
          sportId: (m['sport'] ?? 'cricket').toString(),
          type: TrainingType.coach,
          durationMinutes: 60,
          notes: (m['coachName'] != null
                  ? 'Coach: ${m['coachName']} - ${m['description'] ?? ""}'
                  : (m['description'] ?? ""))
              .toString(),
          startedAt: date,
          completedAt: date.add(const Duration(hours: 1)),
        );
      }).toList();
    }
  } catch (_) {}
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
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
  final playerId = ref.watch(activePlayerIdProvider);
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/players/$playerId/career-statistics');
    final data = res is Map && res['data'] is Map ? res['data'] as Map : (res is Map ? res : {});
    if (data.isNotEmpty) {
      final records = <PlayerRecord>[];
      if (data['highestScore'] != null) {
        records.add(PlayerRecord(
          id: 'rec_hs',
          playerId: playerId,
          sportId: (data['sportId'] ?? 'cricket').toString(),
          metric: 'Highest Score',
          value: (data['highestScore'] as num).toDouble(),
          unit: 'runs',
          achievedAt: DateTime.now(),
          source: 'League Tournament',
        ));
      }
      if (data['bestBowling'] != null) {
        records.add(PlayerRecord(
          id: 'rec_bb',
          playerId: playerId,
          sportId: (data['sportId'] ?? 'cricket').toString(),
          metric: 'Best Bowling',
          value: (data['bestBowling'] as num).toDouble(),
          unit: 'wickets',
          achievedAt: DateTime.now(),
          source: 'Official Match',
        ));
      }
      if (records.isNotEmpty) return records;
    }
  } catch (_) {}
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  return dataSource.getPersonalRecords(playerId);
});

final playerPerformanceReportProvider =
    FutureProvider<PlayerPerformanceReport>((ref) async {
  final playerId = ref.watch(activePlayerIdProvider);
  try {
    final apiClient = ref.watch(apiClientProvider);
    final profile = await ref.watch(playerPerformanceProfileProvider.future);
    final metrics = await ref.watch(performanceMetricsProvider.future);
    final goals = await ref.watch(playerGoalsProvider.future);
    final res = await apiClient.get('/players/$playerId/career-statistics');
    final data = res is Map && res['data'] is Map ? res['data'] as Map : (res is Map ? res : {});

    return PlayerPerformanceReport(
      id: 'rep_perf_$playerId',
      playerId: playerId,
      sportId: profile.primarySport,
      title: 'Performance Intelligence Summary',
      generatedAt: DateTime.now(),
      overview: data.isNotEmpty
          ? 'Verified Player Profile. Total Matches: ${data['totalMatches'] ?? 0}, Career Runs: ${data['totalRuns'] ?? 0}, Wickets: ${data['totalWickets'] ?? 0}.'
          : 'Consistent athlete with steady tactical progress across sessions.',
      metrics: metrics,
      goals: goals,
      videoAnalyses: const [],
      coachNotes: const [
        'Maintain balanced stance and follow-through.',
        'Focus on footwork recovery and hand-eye timing.',
      ],
    );
  } catch (_) {}
  final dataSource = ref.watch(playerPerformanceDataSourceProvider);
  return dataSource.getPerformanceReport(playerId);
});
