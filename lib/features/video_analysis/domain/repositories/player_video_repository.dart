import '../entities/coach_video_review.dart';
import '../entities/performance_snapshot.dart';
import '../entities/player_video.dart';
import '../entities/video_access.dart';
import '../entities/video_analysis_job.dart';
import '../entities/video_analysis_report.dart';
import '../entities/video_analysis_enums.dart';
import '../entities/video_event.dart';
import '../entities/video_highlight.dart';

abstract class PlayerVideoRepository {
  Future<PlayerVideo> createPlayerVideo(PlayerVideo video);
  Future<PlayerVideo?> getPlayerVideo(String id);
  Future<List<PlayerVideo>> getUserVideos(String userId);
  Future<PlayerVideo> updateVideoStatus(String id, PlayerVideoStatus status);
  Future<PlayerVideo> updateVideoVisibility(
      String id, VideoVisibility visibility);
  Future<bool> deletePlayerVideo(String id);

  Future<VideoAccess> grantAccess(VideoAccess access);
  Future<bool> revokeAccess(String videoId, String userId);
  Future<List<VideoAccess>> getAccessList(String videoId);
  Future<bool> hasAccess(String videoId, String userId);

  Future<VideoAnalysisJob> createAnalysisJob(VideoAnalysisJob job);
  Future<VideoAnalysisJob?> getAnalysisJob(String jobId);
  Future<VideoAnalysisJob?> getJobByVideoId(String videoId);
  Future<VideoAnalysisJob> updateJobProgress(
    String jobId,
    JobStatus status,
    double progress, {
    String? errorCode,
  });

  Future<VideoAnalysisReport> saveAnalysisReport(VideoAnalysisReport report);
  Future<VideoAnalysisReport?> getAnalysisReport(String videoId);
  Future<List<VideoEvent>> getVideoEvents(String videoId);
  Future<List<VideoHighlight>> getVideoHighlights(String videoId);

  Future<CoachVideoReview> addCoachReview(CoachVideoReview review);
  Future<List<CoachVideoReview>> getCoachReviews(String videoId);

  Future<List<PerformanceSnapshot>> getPerformanceSnapshots(
    String playerId, {
    String? sportId,
  });
  Future<PerformanceSnapshot> savePerformanceSnapshot(
    PerformanceSnapshot snapshot,
  );
}
