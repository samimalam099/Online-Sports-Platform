import 'dart:async';
import '../../domain/entities/coach_video_review.dart';
import '../../domain/entities/performance_snapshot.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/share_analysis.dart';
import '../../domain/entities/video_access.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_analysis_job.dart';
import '../../domain/entities/video_analysis_report.dart';
import '../../domain/entities/video_analysis_session.dart';
import '../../domain/entities/video_asset.dart';
import '../../domain/entities/video_event.dart';
import '../../domain/entities/video_highlight.dart';

class VideoAnalysisLocalDataSource {
  final List<PlayerVideo> _videos = [];
  final List<VideoAnalysisJob> _jobs = [];
  final List<VideoAccess> _accessList = [];
  final List<CoachVideoReview> _coachReviews = [];
  final List<VideoAnalysisReport> _reports = [];
  final List<VideoEvent> _events = [];
  final List<VideoHighlight> _highlights = [];
  final List<PerformanceSnapshot> _snapshots = [];

  final Map<String, List<int>> _uploadChunks = {};

  VideoAnalysisLocalDataSource() {
    _seedData();
  }

  void _seedData() {
    // Clean production state
  }

  Future<String> prepareUpload(String ownerId, String fileName) async {
    final sessionId = 'up_${DateTime.now().millisecondsSinceEpoch}';
    _uploadChunks[sessionId] = [];
    return sessionId;
  }

  Future<bool> uploadChunk(String sessionId, List<int> data) async {
    if (!_uploadChunks.containsKey(sessionId)) return false;
    _uploadChunks[sessionId]!.addAll(data);
    return true;
  }

  Future<String> completeUpload(String sessionId) async {
    _uploadChunks.remove(sessionId);
    return 'videos/uploads/$sessionId.mp4';
  }

  // Videos
  Future<PlayerVideo> createVideo(PlayerVideo video) async {
    _videos.add(video);
    _accessList.add(
      VideoAccess(
        id: 'acc_${DateTime.now().millisecondsSinceEpoch}',
        videoId: video.id,
        userId: video.ownerId,
        role: VideoAccessRole.owner,
      ),
    );
    return video;
  }

  Future<PlayerVideo?> getVideo(String id) async {
    try {
      return _videos.firstWhere(
          (v) => v.id == id && v.status != PlayerVideoStatus.deleted);
    } catch (_) {
      return null;
    }
  }

  Future<List<PlayerVideo>> getUserVideos(String userId) async {
    return _videos
        .where(
            (v) => v.ownerId == userId && v.status != PlayerVideoStatus.deleted)
        .toList();
  }

  Future<PlayerVideo> updateVideoStatus(
      String id, PlayerVideoStatus status) async {
    final idx = _videos.indexWhere((v) => v.id == id);
    if (idx == -1) throw Exception('Video not found');
    final updated =
        _videos[idx].copyWith(status: status, updatedAt: DateTime.now());
    _videos[idx] = updated;
    return updated;
  }

  Future<PlayerVideo> updateVideoVisibility(
      String id, VideoVisibility visibility) async {
    final idx = _videos.indexWhere((v) => v.id == id);
    if (idx == -1) throw Exception('Video not found');
    final updated = _videos[idx]
        .copyWith(visibility: visibility, updatedAt: DateTime.now());
    _videos[idx] = updated;
    return updated;
  }

  Future<bool> deleteVideo(String id) async {
    final idx = _videos.indexWhere((v) => v.id == id);
    if (idx != -1) {
      _videos[idx] = _videos[idx].copyWith(
        status: PlayerVideoStatus.deleted,
        updatedAt: DateTime.now(),
      );
      return true;
    }
    return false;
  }

  // Access Controls
  Future<VideoAccess> grantAccess(VideoAccess access) async {
    _accessList.add(access);
    return access;
  }

  Future<bool> revokeAccess(String videoId, String userId) async {
    final idx = _accessList
        .indexWhere((a) => a.videoId == videoId && a.userId == userId);
    if (idx != -1) {
      _accessList[idx] = VideoAccess(
        id: _accessList[idx].id,
        videoId: videoId,
        userId: userId,
        role: _accessList[idx].role,
        status: VideoAccessStatus.revoked,
      );
      return true;
    }
    return false;
  }

  Future<List<VideoAccess>> getAccessList(String videoId) async {
    return _accessList
        .where((a) => a.videoId == videoId && a.isActive)
        .toList();
  }

  Future<bool> hasAccess(String videoId, String userId) async {
    final video = await getVideo(videoId);
    if (video == null) return false;
    if (video.ownerId == userId) return true;

    final access = _accessList.where(
      (a) => a.videoId == videoId && a.userId == userId && a.isActive,
    );
    return access.isNotEmpty;
  }

  // Jobs
  Future<VideoAnalysisJob> createJob(VideoAnalysisJob job) async {
    final idx = _jobs.indexWhere((j) => j.id == job.id);
    if (idx != -1) {
      _jobs[idx] = job;
    } else {
      _jobs.add(job);
    }
    return job;
  }

  Future<VideoAnalysisJob?> getJob(String id) async {
    try {
      return _jobs.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<VideoAnalysisJob?> getJobByVideoId(String videoId) async {
    try {
      return _jobs.lastWhere((j) => j.videoId == videoId);
    } catch (_) {
      return null;
    }
  }

  Future<VideoAnalysisJob> updateJobProgress(
    String jobId,
    JobStatus status,
    double progress, {
    String? errorCode,
  }) async {
    final idx = _jobs.indexWhere((j) => j.id == jobId);
    if (idx == -1) throw Exception('Job not found');
    final updated = _jobs[idx].copyWith(
      status: status,
      progress: progress,
      errorCode: errorCode,
      completedAt: status == JobStatus.completed || status == JobStatus.failed
          ? DateTime.now()
          : null,
    );
    _jobs[idx] = updated;
    return updated;
  }

  // Reports, Events & Highlights
  Future<VideoAnalysisReport> saveReport(VideoAnalysisReport report) async {
    _reports.add(report);
    return report;
  }

  Future<VideoAnalysisReport?> getReport(String videoId) async {
    try {
      return _reports.firstWhere((r) => r.sessionId == videoId);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveEvents(List<VideoEvent> events) async {
    _events.addAll(events);
  }

  Future<List<VideoEvent>> getEvents(String videoId) async {
    return _events.where((e) => e.videoId == videoId).toList();
  }

  Future<void> saveHighlights(List<VideoHighlight> highlights) async {
    _highlights.addAll(highlights);
  }

  Future<List<VideoHighlight>> getHighlights(String videoId) async {
    return _highlights.where((h) => h.videoId == videoId).toList();
  }

  // Coach Reviews
  Future<CoachVideoReview> addCoachReview(CoachVideoReview review) async {
    _coachReviews.add(review);
    return review;
  }

  Future<List<CoachVideoReview>> getCoachReviews(String videoId) async {
    return _coachReviews.where((r) => r.videoId == videoId).toList();
  }

  // Snapshots
  Future<List<PerformanceSnapshot>> getSnapshots(String playerId,
      {String? sportId}) async {
    return _snapshots.where((s) {
      if (s.playerId != playerId) return false;
      if (sportId != null && s.sportId != sportId) return false;
      return true;
    }).toList();
  }

  Future<PerformanceSnapshot> saveSnapshot(PerformanceSnapshot snapshot) async {
    _snapshots.add(snapshot);
    return snapshot;
  }

  // Legacy compatibility methods
  final List<VideoAnalysisSession> _legacySessions = [];
  final List<ShareAnalysis> _legacyShares = [];

  Future<void> saveSession(VideoAnalysisSession session) async {
    final idx = _legacySessions.indexWhere((s) => s.id == session.id);
    if (idx != -1) {
      _legacySessions[idx] = session;
    } else {
      _legacySessions.add(session);
    }
  }

  Future<VideoAnalysisSession?> getSessionById(String id) async {
    try {
      return _legacySessions.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveJob(VideoAnalysisJob job) async {
    await createJob(job);
  }

  Future<VideoAnalysisJob?> getJobById(String id) async {
    return getJob(id);
  }

  Future<VideoAnalysisReport?> getReportBySessionId(String sessionId) async {
    return getReport(sessionId);
  }

  final List<VideoAsset> _legacyAssets = [];

  Future<void> saveAsset(VideoAsset asset) async {
    final idx = _legacyAssets.indexWhere((a) => a.id == asset.id);
    if (idx != -1) {
      _legacyAssets[idx] = asset;
    } else {
      _legacyAssets.add(asset);
    }
  }

  Future<VideoAsset?> getAssetById(String id) async {
    try {
      return _legacyAssets.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<VideoAnalysisSession>> getSessionsForUser(
    String userId, {
    String? sportId,
    String? analysisType,
  }) async {
    return _legacySessions.where((s) {
      if (s.userId != userId) return false;
      if (sportId != null && s.sportId != sportId) return false;
      if (analysisType != null && s.analysisType != analysisType) return false;
      return true;
    }).toList();
  }

  Future<void> deleteSession(String sessionId) async {
    _legacySessions.removeWhere((s) => s.id == sessionId);
  }

  Future<void> saveShare(ShareAnalysis share) async {
    _legacyShares.add(share);
  }

  Future<void> saveCoachReview(CoachVideoReview review) async {
    await addCoachReview(review);
  }
}
