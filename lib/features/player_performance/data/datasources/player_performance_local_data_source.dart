import '../../domain/entities/performance_comparison.dart';
import '../../domain/entities/performance_metric.dart';
import '../../domain/entities/player_goal.dart';
import '../../domain/entities/player_performance_profile.dart';
import '../../domain/entities/player_performance_report.dart';
import '../../domain/entities/player_record.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/training_session.dart';

class PlayerPerformanceLocalDataSource {
  final List<PlayerPerformanceProfile> _profiles = [];
  final List<PerformanceMetric> _metrics = [];
  final List<PlayerGoal> _goals = [];
  final List<TrainingSession> _sessions = [];
  final List<PlayerVideo> _videos = [];
  final List<PlayerRecord> _records = [];

  Future<PlayerPerformanceProfile> getProfile(String playerId) async {
    final idx = _profiles.indexWhere((p) => p.playerId == playerId);
    if (idx >= 0) return _profiles[idx];
    return PlayerPerformanceProfile(
      id: 'prof_$playerId',
      playerId: playerId,
      primarySport: 'badminton',
      skillLevel: 'intermediate',
      experienceYears: 2,
      preferredPosition: 'Single',
      goalsSummary: 'Continuous improvement',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Future<List<PerformanceMetric>> getMetrics(String playerId) async {
    return _metrics.where((m) => m.playerId == playerId).toList();
  }

  Future<List<PlayerGoal>> getGoals(String playerId) async {
    return _goals.where((g) => g.playerId == playerId).toList();
  }

  Future<PlayerGoal> createGoal(PlayerGoal goal) async {
    _goals.add(goal);
    return goal;
  }

  Future<List<TrainingSession>> getTrainingHistory(String playerId) async {
    return _sessions.where((s) => s.playerId == playerId).toList();
  }

  Future<TrainingSession> createTrainingSession(TrainingSession session) async {
    _sessions.add(session);
    return session;
  }

  Future<List<PlayerVideo>> getVideos(String playerId) async {
    return _videos.where((v) => v.playerId == playerId).toList();
  }

  Future<List<PerformanceComparison>> getPerformanceComparison(
      String playerId) async {
    return const [];
  }

  Future<List<PlayerRecord>> getPersonalRecords(String playerId) async {
    return _records.where((r) => r.playerId == playerId).toList();
  }

  Future<PlayerPerformanceReport> getPerformanceReport(String playerId) async {
    final profile = await getProfile(playerId);
    final metrics = await getMetrics(playerId);
    final goals = await getGoals(playerId);

    return PlayerPerformanceReport(
      id: 'rep_perf_$playerId',
      playerId: playerId,
      sportId: profile.primarySport,
      title: 'Player Performance Summary',
      generatedAt: DateTime.now(),
      overview: metrics.isEmpty
          ? 'No recorded performance metrics yet.'
          : '${metrics.length} recorded metric(s) and ${goals.length} active goal(s).',
      metrics: metrics,
      goals: goals,
      coachNotes: const [],
    );
  }
}
