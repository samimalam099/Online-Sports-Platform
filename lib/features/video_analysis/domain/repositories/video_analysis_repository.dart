import '../entities/coach_video_review.dart';
import '../entities/progress_comparison.dart';
import '../entities/share_analysis.dart';
import '../entities/video_analysis_enums.dart';
import '../entities/video_analysis_job.dart';
import '../entities/video_analysis_report.dart';
import '../entities/video_analysis_session.dart';

abstract class VideoAnalysisRepository {
  Future<VideoAnalysisSession> createSession({
    required String userId,
    required String sportId,
    required String analysisType,
    required String videoId,
  });

  Future<VideoAnalysisJob> startAnalysis(String sessionId);

  Stream<VideoAnalysisJob> getAnalysisStatus(String jobId);

  Future<VideoAnalysisReport> getAnalysisResult(String sessionId);

  Future<List<VideoAnalysisSession>> getHistory({
    required String userId,
    String? sportId,
    String? analysisType,
  });

  Future<void> deleteAnalysis(String sessionId);

  Future<ShareAnalysis> shareAnalysis({
    required String sessionId,
    required PrivacyLevel privacyLevel,
  });

  Future<CoachVideoReview> requestCoachReview({
    required String sessionId,
    required String coachId,
    required String coachName,
    required String comment,
  });

  Future<ProgressComparison> getProgressComparison({
    required String userId,
    required String sportId,
    required String analysisType,
  });
}
