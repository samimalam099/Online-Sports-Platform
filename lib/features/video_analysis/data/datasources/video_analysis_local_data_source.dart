import '../../domain/entities/coach_video_review.dart';
import '../../domain/entities/share_analysis.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_analysis_job.dart';
import '../../domain/entities/video_analysis_report.dart';
import '../../domain/entities/video_analysis_session.dart';
import '../../domain/entities/video_asset.dart';

class VideoAnalysisLocalDataSource {
  final List<VideoAsset> _assets = [];
  final List<VideoAnalysisSession> _sessions = [];
  final List<VideoAnalysisJob> _jobs = [];
  final Map<String, VideoAnalysisReport> _reports = {};
  final List<CoachVideoReview> _coachReviews = [];
  final List<ShareAnalysis> _shares = [];

  VideoAnalysisLocalDataSource() {
    _seedDemoData();
  }

  void _seedDemoData() {
    final now = DateTime.now();

    final asset1 = VideoAsset(
      id: 'video_demo_1',
      userId: 'current_user',
      storageReference: 'storage/videos/tennis_serve_1.mp4',
      fileName: 'tennis_serve_1.mp4',
      mimeType: 'video/mp4',
      sizeBytes: 15400000,
      durationSeconds: 12.5,
      width: 1920,
      height: 1080,
      thumbnailReference: 'assets/images/tennis_thumbnail.jpg',
      uploadStatus: UploadStatus.uploaded,
      createdAt: now.subtract(const Duration(days: 3)),
    );

    final session1 = VideoAnalysisSession(
      id: 'session_demo_1',
      userId: 'current_user',
      sportId: 'tennis',
      analysisType: 'serve',
      videoId: asset1.id,
      status: SessionStatus.completed,
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(days: 3)),
    );

    _assets.add(asset1);
    _sessions.add(session1);
  }

  Future<void> saveAsset(VideoAsset asset) async {
    _assets.removeWhere((a) => a.id == asset.id);
    _assets.add(asset);
  }

  Future<VideoAsset?> getAssetById(String id) async {
    try {
      return _assets.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSession(VideoAnalysisSession session) async {
    _sessions.removeWhere((s) => s.id == session.id);
    _sessions.add(session);
  }

  Future<VideoAnalysisSession?> getSessionById(String id) async {
    try {
      return _sessions.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<VideoAnalysisSession>> getSessionsForUser(
    String userId, {
    String? sportId,
    String? analysisType,
  }) async {
    return _sessions.where((s) {
      if (s.userId != userId) return false;
      if (sportId != null && s.sportId != sportId) return false;
      if (analysisType != null && s.analysisType != analysisType) return false;
      return true;
    }).toList();
  }

  Future<void> saveJob(VideoAnalysisJob job) async {
    _jobs.removeWhere((j) => j.id == job.id);
    _jobs.add(job);
  }

  Future<VideoAnalysisJob?> getJobById(String id) async {
    try {
      return _jobs.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveReport(VideoAnalysisReport report) async {
    _reports[report.sessionId] = report;
  }

  Future<VideoAnalysisReport?> getReportBySessionId(String sessionId) async {
    return _reports[sessionId];
  }

  Future<void> deleteSession(String sessionId) async {
    final session = await getSessionById(sessionId);
    if (session != null) {
      _assets.removeWhere((a) => a.id == session.videoId);
      _sessions.removeWhere((s) => s.id == sessionId);
      _jobs.removeWhere((j) => j.sessionId == sessionId);
      _reports.remove(sessionId);
      _coachReviews.removeWhere((c) => c.videoAnalysisId == sessionId);
      _shares.removeWhere((s) => s.videoAnalysisId == sessionId);
    }
  }

  Future<void> saveCoachReview(CoachVideoReview review) async {
    _coachReviews.add(review);
  }

  Future<void> saveShare(ShareAnalysis share) async {
    _shares.add(share);
  }
}
