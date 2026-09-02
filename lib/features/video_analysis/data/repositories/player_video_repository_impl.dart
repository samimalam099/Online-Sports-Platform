import '../../domain/entities/coach_video_review.dart';
import '../../domain/entities/performance_snapshot.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/video_access.dart';
import '../../domain/entities/video_analysis_job.dart';
import '../../domain/entities/video_analysis_report.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_event.dart';
import '../../domain/entities/video_highlight.dart';
import '../../domain/repositories/player_video_repository.dart';
import '../datasources/video_analysis_local_data_source.dart';

class PlayerVideoRepositoryImpl implements PlayerVideoRepository {
  final VideoAnalysisLocalDataSource _dataSource;

  PlayerVideoRepositoryImpl(this._dataSource);

  @override
  Future<PlayerVideo> createPlayerVideo(PlayerVideo video) {
    return _dataSource.createVideo(video);
  }

  @override
  Future<PlayerVideo?> getPlayerVideo(String id) {
    return _dataSource.getVideo(id);
  }

  @override
  Future<List<PlayerVideo>> getUserVideos(String userId) {
    return _dataSource.getUserVideos(userId);
  }

  @override
  Future<PlayerVideo> updateVideoStatus(String id, PlayerVideoStatus status) {
    return _dataSource.updateVideoStatus(id, status);
  }

  @override
  Future<PlayerVideo> updateVideoVisibility(
      String id, VideoVisibility visibility) {
    return _dataSource.updateVideoVisibility(id, visibility);
  }

  @override
  Future<bool> deletePlayerVideo(String id) {
    return _dataSource.deleteVideo(id);
  }

  @override
  Future<VideoAccess> grantAccess(VideoAccess access) {
    return _dataSource.grantAccess(access);
  }

  @override
  Future<bool> revokeAccess(String videoId, String userId) {
    return _dataSource.revokeAccess(videoId, userId);
  }

  @override
  Future<List<VideoAccess>> getAccessList(String videoId) {
    return _dataSource.getAccessList(videoId);
  }

  @override
  Future<bool> hasAccess(String videoId, String userId) {
    return _dataSource.hasAccess(videoId, userId);
  }

  @override
  Future<VideoAnalysisJob> createAnalysisJob(VideoAnalysisJob job) {
    return _dataSource.createJob(job);
  }

  @override
  Future<VideoAnalysisJob?> getAnalysisJob(String jobId) {
    return _dataSource.getJob(jobId);
  }

  @override
  Future<VideoAnalysisJob?> getJobByVideoId(String videoId) {
    return _dataSource.getJobByVideoId(videoId);
  }

  @override
  Future<VideoAnalysisJob> updateJobProgress(
    String jobId,
    JobStatus status,
    double progress, {
    String? errorCode,
  }) {
    return _dataSource.updateJobProgress(
      jobId,
      status,
      progress,
      errorCode: errorCode,
    );
  }

  @override
  Future<VideoAnalysisReport> saveAnalysisReport(VideoAnalysisReport report) {
    return _dataSource.saveReport(report);
  }

  @override
  Future<VideoAnalysisReport?> getAnalysisReport(String videoId) {
    return _dataSource.getReport(videoId);
  }

  @override
  Future<List<VideoEvent>> getVideoEvents(String videoId) {
    return _dataSource.getEvents(videoId);
  }

  @override
  Future<List<VideoHighlight>> getVideoHighlights(String videoId) {
    return _dataSource.getHighlights(videoId);
  }

  @override
  Future<CoachVideoReview> addCoachReview(CoachVideoReview review) {
    return _dataSource.addCoachReview(review);
  }

  @override
  Future<List<CoachVideoReview>> getCoachReviews(String videoId) {
    return _dataSource.getCoachReviews(videoId);
  }

  @override
  Future<List<PerformanceSnapshot>> getPerformanceSnapshots(
    String playerId, {
    String? sportId,
  }) {
    return _dataSource.getSnapshots(playerId, sportId: sportId);
  }

  @override
  Future<PerformanceSnapshot> savePerformanceSnapshot(
    PerformanceSnapshot snapshot,
  ) {
    return _dataSource.saveSnapshot(snapshot);
  }
}
