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
  final List<PlayerPerformanceProfile> _profiles = [
    PlayerPerformanceProfile(
      id: 'prof_usr_101',
      playerId: 'usr_101',
      primarySport: 'badminton',
      secondarySports: const ['tennis', 'cricket'],
      skillLevel: 'intermediate',
      experienceYears: 3,
      preferredPosition: 'Single / Front Court',
      goalsSummary:
          'Improve smash velocity to > 200 km/h & 1st serve consistency',
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
      updatedAt: DateTime.now(),
    ),
  ];

  final List<PerformanceMetric> _metrics = [
    PerformanceMetric(
      id: 'm_1',
      playerId: 'usr_101',
      sportId: 'badminton',
      skillId: 'sk_badminton_smash',
      skillName: 'Smash Speed',
      value: 198.0,
      unit: 'km/h',
      source: MetricSource.videoAnalysis,
      recordedAt: DateTime.now().subtract(const Duration(days: 2)),
      confidence: 0.94,
      generatedAt: DateTime.now().subtract(const Duration(days: 2)),
      reviewStatus: MetricReviewStatus.verified,
    ),
    PerformanceMetric(
      id: 'm_2',
      playerId: 'usr_101',
      sportId: 'badminton',
      skillId: 'sk_badminton_net',
      skillName: 'Net Play Control',
      value: 84.0,
      unit: '%',
      source: MetricSource.coach,
      recordedAt: DateTime.now().subtract(const Duration(days: 5)),
      confidence: 0.90,
      generatedAt: DateTime.now().subtract(const Duration(days: 5)),
      reviewStatus: MetricReviewStatus.verified,
    ),
  ];

  final List<PlayerGoal> _goals = [
    PlayerGoal(
      id: 'g_1',
      playerId: 'usr_101',
      sportId: 'badminton',
      title: 'Improve Smash Velocity',
      description: 'Reach 210 km/h steep smash speed in video analysis',
      targetMetric: 'Smash Speed',
      targetValue: 210.0,
      currentValue: 198.0,
      unit: 'km/h',
      deadline: DateTime.now().add(const Duration(days: 30)),
      status: GoalStatus.active,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  final List<TrainingSession> _sessions = [
    TrainingSession(
      id: 'ts_1',
      playerId: 'usr_101',
      academyId: 'acad_1',
      coachId: 'coach_1',
      sportId: 'badminton',
      type: TrainingType.academy,
      durationMinutes: 90,
      notes: 'Worked on footwork recovery and smash angle precision.',
      startedAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      completedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  final List<PlayerVideo> _videos = [
    PlayerVideo(
      id: 'vid_101',
      playerId: 'usr_101',
      sportId: 'badminton',
      title: 'Smash & Footwork Practice Session',
      description: 'Recorded at Apex Sports Court 2',
      fileReference: 'storage/videos/usr_101/smash_practice.mp4',
      thumbnailReference: 'storage/thumbnails/usr_101/smash_thumb.png',
      durationSeconds: 45,
      status: PlayerVideoStatus.completed,
      uploadedAt: DateTime.now().subtract(const Duration(days: 2)),
      signedUrl:
          'https://storage.sportsplatform.com/videos/usr_101/smash_practice.mp4?token=signed_exp_9999',
    ),
  ];

  final List<VideoAnalysis> _analyses = [
    VideoAnalysis(
      id: 'an_101',
      videoId: 'vid_101',
      playerId: 'usr_101',
      sportId: 'badminton',
      analysisType: AnalysisType.technique,
      status: 'completed',
      summary:
          'Excellent smash wrist snap and elbow extension. Baseline recovery timing can be improved by 12%.',
      metrics: const {
        'smashSpeedKmH': 198.0,
        'wristSnapAngleDeg': 42.5,
        'footworkRecoverySec': 0.85,
      },
      confidence: 0.94,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      moments: const [
        VideoMoment(
          id: 'vm_1',
          analysisId: 'an_101',
          timestampSeconds: 12.0,
          durationSeconds: 3.0,
          type: 'preparation',
          title: 'Jump Preparation',
          description: 'Optimal knee flex before take-off.',
        ),
        VideoMoment(
          id: 'vm_2',
          analysisId: 'an_101',
          timestampSeconds: 24.0,
          durationSeconds: 2.0,
          type: 'impact',
          title: 'Highest Reach Impact',
          description: 'Shuttlecock struck at peak height point.',
        ),
      ],
      coachReviews: [
        VideoCoachReview(
          id: 'cr_1',
          analysisId: 'an_101',
          coachId: 'coach_1',
          coachName: 'Coach Rajesh Kumar',
          comment:
              'Great racket speed! Focus on landing on your non-racket foot to recover faster.',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
      privacy: VideoPrivacyLevel.sharedWithCoach,
    ),
  ];

  final List<PlayerRecord> _records = [
    PlayerRecord(
      id: 'rec_1',
      playerId: 'usr_101',
      sportId: 'badminton',
      metric: 'Fastest Recorded Smash',
      value: 198.0,
      unit: 'km/h',
      achievedAt: DateTime.now().subtract(const Duration(days: 2)),
      source: 'Verified AI Video Analysis',
    ),
  ];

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
