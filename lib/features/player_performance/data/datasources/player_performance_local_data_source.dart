import '../../domain/entities/performance_comparison.dart';
import '../../domain/entities/performance_metric.dart';
import '../../domain/entities/player_goal.dart';
import '../../domain/entities/player_performance_profile.dart';
import '../../domain/entities/player_performance_report.dart';
import '../../domain/entities/player_record.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/training_session.dart';
import '../../domain/entities/video_analysis_intelligence.dart';

class PlayerPerformanceLocalDataSource {
  final List<PlayerPerformanceProfile> _profiles = [];
  final List<PerformanceMetric> _metrics = [];
  final List<PlayerGoal> _goals = [];
  final List<TrainingSession> _sessions = [];
  final List<PlayerVideo> _videos = [];
  final List<VideoAnalysis> _analyses = [];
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

  Future<VideoAnalysis?> getAnalysisForVideo(String videoId) async {
    final idx = _analyses.indexWhere((a) => a.videoId == videoId);
    if (idx >= 0) return _analyses[idx];
    return null;
  }

  Future<List<PerformanceComparison>> getPerformanceComparison(
      String playerId) async {
    return const [
      PerformanceComparison(
        metricName: 'Smash Speed',
        previousValue: 182.0,
        currentValue: 198.0,
        unit: 'km/h',
        changePercentage: 8.79,
        periodLabel: 'Last 30 Days',
      ),
      PerformanceComparison(
        metricName: 'Net Play Control',
        previousValue: 78.0,
        currentValue: 84.0,
        unit: '%',
        changePercentage: 7.69,
        periodLabel: 'Last 30 Days',
      ),
    ];
  }

  Future<List<PlayerRecord>> getPersonalRecords(String playerId) async {
    return _records.where((r) => r.playerId == playerId).toList();
  }

  Future<PlayerPerformanceReport> getPerformanceReport(String playerId) async {
    final profile = await getProfile(playerId);
    final metrics = await getMetrics(playerId);
    final goals = await getGoals(playerId);
    final videos = await getVideos(playerId);
    final videoAnalyses = <VideoAnalysis>[];
    for (final v in videos) {
      final a = await getAnalysisForVideo(v.id);
      if (a != null) videoAnalyses.add(a);
    }

    return PlayerPerformanceReport(
      id: 'rep_perf_$playerId',
      playerId: playerId,
      sportId: profile.primarySport,
      title: 'Weekly Performance Intelligence Summary',
      generatedAt: DateTime.now(),
      overview:
          'Player demonstrates an 8.8% increase in Smash Speed and consistent net control. Footwork recovery is the key training area for next week.',
      metrics: metrics,
      goals: goals,
      videoAnalyses: videoAnalyses,
      coachNotes: const [
        'Focus on non-racket leg landing stability.',
        'Maintain high contact point during drop shots.',
      ],
    );
  }

  Future<VideoCoachReview> addCoachReview({
    required String analysisId,
    required String coachId,
    required String coachName,
    required String comment,
  }) async {
    final idx = _analyses.indexWhere((a) => a.id == analysisId);
    final review = VideoCoachReview(
      id: 'cr_${DateTime.now().millisecondsSinceEpoch}',
      analysisId: analysisId,
      coachId: coachId,
      coachName: coachName,
      comment: comment,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (idx >= 0) {
      final updatedReviews =
          List<VideoCoachReview>.from(_analyses[idx].coachReviews)..add(review);
      final existing = _analyses[idx];
      _analyses[idx] = VideoAnalysis(
        id: existing.id,
        videoId: existing.videoId,
        playerId: existing.playerId,
        sportId: existing.sportId,
        analysisType: existing.analysisType,
        status: existing.status,
        summary: existing.summary,
        metrics: existing.metrics,
        confidence: existing.confidence,
        createdAt: existing.createdAt,
        moments: existing.moments,
        coachReviews: updatedReviews,
        privacy: existing.privacy,
      );
    }
    return review;
  }
}
