import 'dart:async';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/coach_video_review.dart';
import '../../domain/entities/progress_comparison.dart';
import '../../domain/entities/share_analysis.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_analysis_job.dart';
import '../../domain/entities/video_analysis_report.dart';
import '../../domain/entities/video_analysis_session.dart';
import '../../domain/repositories/video_analysis_repository.dart';
import '../../domain/services/pose_analysis_service.dart';
import '../../domain/services/video_ai_analysis_service.dart';
import '../datasources/video_analysis_local_data_source.dart';

class VideoAnalysisRepositoryImpl implements VideoAnalysisRepository {
  final ApiClient? _apiClient;
  final VideoAnalysisLocalDataSource _dataSource;
  final PoseAnalysisService _poseService;
  final VideoAiAnalysisService _aiService;

  VideoAnalysisRepositoryImpl({
    required VideoAnalysisLocalDataSource dataSource,
    required PoseAnalysisService poseService,
    required VideoAiAnalysisService aiService,
    ApiClient? apiClient,
  })  : _dataSource = dataSource,
        _poseService = poseService,
        _aiService = aiService,
        _apiClient = apiClient;

  @override
  Future<VideoAnalysisSession> createSession({
    required String userId,
    required String sportId,
    required String analysisType,
    required String videoId,
  }) async {
    if (_apiClient != null) {
      try {
        final res = await _apiClient.post('/video-analysis/sessions', data: {
          'sportId': sportId,
          'analysisType': analysisType,
          'videoId': videoId,
        });
        final data = res is Map && res['data'] is Map ? res['data'] as Map : (res is Map ? res : {});
        if (data.isNotEmpty) {
          final id = (data['id'] ?? 'session_${DateTime.now().millisecondsSinceEpoch}').toString();
          final session = VideoAnalysisSession(
            id: id,
            userId: userId,
            sportId: sportId,
            analysisType: analysisType,
            videoId: videoId,
            status: SessionStatus.draft,
            createdAt: DateTime.tryParse(data['createdAt']?.toString() ?? '') ?? DateTime.now(),
            updatedAt: DateTime.tryParse(data['updatedAt']?.toString() ?? '') ?? DateTime.now(),
          );
          await _dataSource.saveSession(session);
          return session;
        }
      } catch (_) {}
    }

    final session = VideoAnalysisSession(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      sportId: sportId,
      analysisType: analysisType,
      videoId: videoId,
      status: SessionStatus.draft,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _dataSource.saveSession(session);
    return session;
  }

  @override
  Future<VideoAnalysisJob> startAnalysis(String sessionId) async {
    final session = await _dataSource.getSessionById(sessionId);
    if (session == null) {
      throw Exception('Session $sessionId not found');
    }

    final jobId = 'job_${DateTime.now().millisecondsSinceEpoch}';
    final job = VideoAnalysisJob(
      id: jobId,
      sessionId: sessionId,
      videoId: session.videoId,
      status: JobStatus.queued,
      progress: 0.0,
      startedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );

    await _dataSource.saveJob(job);
    await _dataSource
        .saveSession(session.copyWith(status: SessionStatus.queued));

    // Asynchronously run analysis pipeline
    _runAsyncAnalysisPipeline(job, session);

    return job;
  }

  Future<void> _runAsyncAnalysisPipeline(
    VideoAnalysisJob job,
    VideoAnalysisSession session,
  ) async {
    try {
      // 1. Queued -> Processing 15%
      await Future.delayed(const Duration(milliseconds: 300));
      var currentJob = job.copyWith(
        status: JobStatus.processing,
        progress: 0.15,
      );
      await _dataSource.saveJob(currentJob);
      await _dataSource
          .saveSession(session.copyWith(status: SessionStatus.processing));

      // 2. Pose Extraction -> 45%
      final poseFrames = await _poseService.extractPose(
        videoStorageReference: session.videoId,
        sampleRateFps: 30.0,
      );
      final movements = await _poseService.trackMovement(
        frames: poseFrames,
        sportId: session.sportId,
      );

      currentJob = currentJob.copyWith(progress: 0.45);
      await _dataSource.saveJob(currentJob);

      // 3. AI Performance Interpretation -> 80%
      await Future.delayed(const Duration(milliseconds: 300));
      final report = await _aiService.analyze(
        sessionId: session.id,
        sportId: session.sportId,
        analysisType: session.analysisType,
        movements: movements,
        cvMetrics: const [],
      );
      await _dataSource.saveReport(report);

      currentJob = currentJob.copyWith(progress: 0.80);
      await _dataSource.saveJob(currentJob);

      // 4. Finalize Job & Session -> 100% (Completed)
      await Future.delayed(const Duration(milliseconds: 300));
      currentJob = currentJob.copyWith(
        status: JobStatus.completed,
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      await _dataSource.saveJob(currentJob);
      await _dataSource
          .saveSession(session.copyWith(status: SessionStatus.completed));
    } catch (e) {
      final failedJob = job.copyWith(
        status: JobStatus.failed,
        errorCode: e.toString(),
      );
      await _dataSource.saveJob(failedJob);
      await _dataSource
          .saveSession(session.copyWith(status: SessionStatus.failed));
    }
  }

  @override
  Stream<VideoAnalysisJob> getAnalysisStatus(String jobId) async* {
    while (true) {
      final job = await _dataSource.getJobById(jobId);
      if (job != null) {
        yield job;
        if (job.status == JobStatus.completed ||
            job.status == JobStatus.failed) {
          break;
        }
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  @override
  Future<VideoAnalysisReport> getAnalysisResult(String sessionId) async {
    final report = await _dataSource.getReportBySessionId(sessionId);
    if (report == null) {
      throw Exception('Report for session $sessionId not found');
    }
    return report;
  }

  @override
  Future<List<VideoAnalysisSession>> getHistory({
    required String userId,
    String? sportId,
    String? analysisType,
  }) async {
    if (_apiClient != null) {
      try {
        final res = await _apiClient.get('/video-analysis/sessions');
        final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
        if (raw.isNotEmpty) {
          final items = raw.map((item) {
            final m = Map<String, dynamic>.from(item as Map);
            return VideoAnalysisSession(
              id: (m['id'] ?? '').toString(),
              userId: (m['userId'] ?? userId).toString(),
              sportId: (m['sportId'] ?? 'cricket').toString(),
              analysisType: (m['analysisType'] ?? 'biomechanical').toString(),
              videoId: (m['videoId'] ?? '').toString(),
              status: SessionStatus.completed,
              createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
              updatedAt: DateTime.tryParse(m['updatedAt']?.toString() ?? '') ?? DateTime.now(),
            );
          }).toList();
          return items;
        }
      } catch (_) {}
    }
    return _dataSource.getSessionsForUser(
      userId,
      sportId: sportId,
      analysisType: analysisType,
    );
  }

  @override
  Future<void> deleteAnalysis(String sessionId) async {
    await _dataSource.deleteSession(sessionId);
  }

  @override
  Future<ShareAnalysis> shareAnalysis({
    required String sessionId,
    required PrivacyLevel privacyLevel,
  }) async {
    final share = ShareAnalysis(
      id: 'share_${DateTime.now().millisecondsSinceEpoch}',
      videoAnalysisId: sessionId,
      privacyLevel: privacyLevel,
      shareUrl: 'https://sportsplatform.com/v/$sessionId?key=sec_link_99',
      sharedAt: DateTime.now(),
    );

    await _dataSource.saveShare(share);
    return share;
  }

  @override
  Future<CoachVideoReview> requestCoachReview({
    required String sessionId,
    required String coachId,
    required String coachName,
    required String comment,
  }) async {
    if (_apiClient != null) {
      try {
        await _apiClient.post('/video-analysis/sessions/$sessionId/feedback', data: {
          'feedback': comment,
        });
      } catch (_) {}
    }
    final review = CoachVideoReview(
      id: 'review_${DateTime.now().millisecondsSinceEpoch}',
      videoAnalysisId: sessionId,
      coachId: coachId,
      coachName: coachName,
      comment: comment,
      createdAt: DateTime.now(),
      status: CoachReviewStatus.requested,
    );

    await _dataSource.saveCoachReview(review);
    return review;
  }

  @override
  Future<ProgressComparison> getProgressComparison({
    required String userId,
    required String sportId,
    required String analysisType,
  }) async {
    final sessions = await getHistory(
      userId: userId,
      sportId: sportId,
      analysisType: analysisType,
    );

    final metricTrends = <MetricTrend>[
      const MetricTrend(
        metricName: 'Balance Score',
        direction: MetricTrendDirection.improving,
        changeDescription: '+6% improvement over last 3 sessions',
        historicalValues: [78.0, 82.0, 88.0],
      ),
      const MetricTrend(
        metricName: 'Contact Point Extension',
        direction: MetricTrendDirection.stable,
        changeDescription: 'Consistent reach maintained across sessions',
        historicalValues: [2.30, 2.32, 2.35],
      ),
    ];

    return ProgressComparison(
      sportId: sportId,
      analysisType: analysisType,
      sessions: sessions,
      metricTrends: metricTrends,
      overallTrend: MetricTrendDirection.improving,
      summary:
          'Overall technical form shows consistent improvement over past sessions.',
    );
  }
}
