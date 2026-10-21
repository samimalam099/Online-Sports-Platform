import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/video_analysis_local_data_source.dart';
import '../../data/repositories/mock_video_storage_repository.dart';
import '../../data/repositories/player_video_repository_impl.dart';
import '../../data/repositories/sports_analysis_rule_repository_impl.dart';
import '../../data/repositories/video_analysis_repository_impl.dart';
import '../../data/services/mock_media_storage_service.dart';
import '../../data/services/mock_pose_analysis_engine.dart';
import '../../data/services/mock_pose_analysis_service.dart';
import '../../data/services/mock_video_ai_analysis_service.dart';
import '../../data/services/mock_video_processing_service.dart';
import '../../data/services/mock_video_upload_service.dart';
import '../../domain/entities/coach_video_review.dart';
import '../../domain/entities/performance_snapshot.dart';
import '../../domain/entities/player_video.dart';
import '../../domain/entities/progress_comparison.dart';
import '../../domain/entities/sport_video_analysis_configuration.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_analysis_job.dart';
import '../../domain/entities/video_analysis_report.dart';
import '../../domain/entities/video_analysis_session.dart';
import '../../domain/entities/video_asset.dart';
import '../../domain/entities/video_event.dart';
import '../../domain/entities/video_highlight.dart';
import '../../domain/repositories/player_video_repository.dart';
import '../../domain/repositories/sports_analysis_rule_repository.dart';
import '../../domain/repositories/video_analysis_repository.dart';
import '../../domain/repositories/video_storage_repository.dart';
import '../../domain/services/media_storage_service.dart';
import '../../domain/services/pose_analysis_engine.dart';
import '../../domain/services/pose_analysis_service.dart';
import '../../domain/services/sport_video_analyzer.dart';
import '../../domain/services/video_ai_analysis_service.dart';
import '../../domain/services/video_processing_service.dart';
import '../../domain/services/video_upload_service.dart';

// Data Sources & Infrastructure
final videoAnalysisLocalDataSourceProvider =
    Provider<VideoAnalysisLocalDataSource>((ref) {
  return VideoAnalysisLocalDataSource();
});

final playerVideoRepositoryProvider = Provider<PlayerVideoRepository>((ref) {
  final ds = ref.watch(videoAnalysisLocalDataSourceProvider);
  return PlayerVideoRepositoryImpl(ds);
});

final videoUploadServiceProvider = Provider<VideoUploadService>((ref) {
  final ds = ref.watch(videoAnalysisLocalDataSourceProvider);
  return MockVideoUploadService(ds);
});

final mediaStorageServiceProvider = Provider<MediaStorageService>((ref) {
  return MockMediaStorageService();
});

final videoProcessingServiceProvider = Provider<VideoProcessingService>((ref) {
  return MockVideoProcessingService();
});

final poseAnalysisEngineProvider = Provider<PoseAnalysisEngine>((ref) {
  return MockPoseAnalysisEngine();
});

final sportVideoAnalyzersProvider =
    Provider<Map<String, SportVideoAnalyzer>>((ref) {
  return {
    'cricket': CricketVideoAnalyzer(),
    'football': FootballVideoAnalyzer(),
    'tennis': TennisVideoAnalyzer(),
    'badminton': BadmintonVideoAnalyzer(),
    'basketball': BasketballVideoAnalyzer(),
  };
});

final videoStorageRepositoryProvider = Provider<VideoStorageRepository>((ref) {
  final ds = ref.watch(videoAnalysisLocalDataSourceProvider);
  return MockVideoStorageRepository(ds);
});

final sportsAnalysisRuleRepositoryProvider =
    Provider<SportsAnalysisRuleRepository>((ref) {
  return SportsAnalysisRuleRepositoryImpl();
});

final poseAnalysisServiceProvider = Provider<PoseAnalysisService>((ref) {
  return MockPoseAnalysisService();
});

final videoAiAnalysisServiceProvider = Provider<VideoAiAnalysisService>((ref) {
  return MockVideoAiAnalysisService();
});

final videoAnalysisRepositoryProvider =
    Provider<VideoAnalysisRepository>((ref) {
  final ds = ref.watch(videoAnalysisLocalDataSourceProvider);
  final pose = ref.watch(poseAnalysisServiceProvider);
  final ai = ref.watch(videoAiAnalysisServiceProvider);
  final apiClient = ref.watch(apiClientProvider);
  return VideoAnalysisRepositoryImpl(
    dataSource: ds,
    poseService: pose,
    aiService: ai,
    apiClient: apiClient,
  );
});

// Selection States
final selectedVideoSportIdProvider = StateProvider<String?>((ref) => 'cricket');
final selectedAnalysisTypeIdProvider = StateProvider<String?>((ref) => 'swing');

// User Videos
final userVideosProvider =
    FutureProvider.family<List<PlayerVideo>, String>((ref, userId) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getUserVideos(userId);
});

final playerVideoDetailProvider =
    FutureProvider.family<PlayerVideo?, String>((ref, videoId) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getPlayerVideo(videoId);
});

final videoJobProvider =
    FutureProvider.family<VideoAnalysisJob?, String>((ref, videoId) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getJobByVideoId(videoId);
});

final videoEventsProvider =
    FutureProvider.family<List<VideoEvent>, String>((ref, videoId) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getVideoEvents(videoId);
});

final videoHighlightsProvider =
    FutureProvider.family<List<VideoHighlight>, String>((ref, videoId) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getVideoHighlights(videoId);
});

final coachReviewsProvider =
    FutureProvider.family<List<CoachVideoReview>, String>((ref, videoId) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getCoachReviews(videoId);
});

final performanceSnapshotsProvider =
    FutureProvider.family<List<PerformanceSnapshot>, String>(
        (ref, playerId) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getPerformanceSnapshots(playerId);
});

// Legacy Compatibility State & Providers
class SelectedVideoState {
  final String? filePath;
  final String? fileName;
  final String? mimeType;
  final int? sizeBytes;
  final double? durationSeconds;
  final String? videoAssetId;
  final String? sportId;
  final String? analysisTypeId;

  const SelectedVideoState({
    this.filePath,
    this.fileName,
    this.mimeType,
    this.sizeBytes,
    this.durationSeconds,
    this.videoAssetId,
    this.sportId,
    this.analysisTypeId,
  });

  SelectedVideoState copyWith({
    String? filePath,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    double? durationSeconds,
    String? videoAssetId,
    String? sportId,
    String? analysisTypeId,
  }) {
    return SelectedVideoState(
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      videoAssetId: videoAssetId ?? this.videoAssetId,
      sportId: sportId ?? this.sportId,
      analysisTypeId: analysisTypeId ?? this.analysisTypeId,
    );
  }
}

final selectedVideoStateProvider =
    StateProvider<SelectedVideoState?>((ref) => null);

class UploadStatusState {
  final UploadStatus status;
  final double progress;
  const UploadStatusState(
      {this.status = UploadStatus.selecting, this.progress = 1.0});
}

class MockVideoUploadNotifier
    extends StateNotifier<AsyncValue<UploadStatusState>> {
  MockVideoUploadNotifier() : super(const AsyncData(UploadStatusState()));

  Future<VideoAsset?> startUpload({
    required String userId,
    required String filePath,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
  }) async {
    return VideoAsset(
      id: 'asset_1',
      userId: userId,
      storageReference: filePath,
      thumbnailReference: 'thumbs/asset_1.jpg',
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      durationSeconds: 15.0,
      width: 1920,
      height: 1080,
      uploadStatus: UploadStatus.uploaded,
      createdAt: DateTime.now(),
    );
  }
}

final videoUploadNotifierProvider = StateNotifierProvider<
    MockVideoUploadNotifier, AsyncValue<UploadStatusState>>(
  (ref) => MockVideoUploadNotifier(),
);

class MockAnalysisProcessingNotifier
    extends StateNotifier<AsyncValue<VideoAnalysisJob?>> {
  MockAnalysisProcessingNotifier() : super(const AsyncData(null));

  Future<VideoAnalysisJob> startSessionAndAnalysis({
    required String userId,
    required String sportId,
    required String analysisType,
    required String videoId,
  }) async {
    return VideoAnalysisJob(
      id: 'job_1',
      videoId: videoId,
      playerId: userId,
      sportId: sportId,
      status: JobStatus.completed,
      progress: 100.0,
      createdAt: DateTime.now(),
    );
  }
}

final analysisProcessingNotifierProvider = StateNotifierProvider<
    MockAnalysisProcessingNotifier, AsyncValue<VideoAnalysisJob?>>(
  (ref) => MockAnalysisProcessingNotifier(),
);

final progressComparisonProvider =
    FutureProvider.family<ProgressComparison, Object>((ref, params) async {
  return const ProgressComparison(
    sportId: 'cricket',
    analysisType: 'Cover Drive',
    sessions: [],
    metricTrends: [],
    overallTrend: MetricTrendDirection.improving,
    summary: 'Consistent improvement observed across sessions.',
  );
});
final availableAnalysisTypesProvider =
    FutureProvider.family((ref, String sportId) async => [
          SportVideoAnalysisConfiguration(
            sportId: sportId,
            sportName: sportId.toUpperCase(),
            analysisTypes: const [
              AnalysisTypeInfo(
                  id: 'swing',
                  name: 'Swing Analysis',
                  description: 'Biomechanics',
                  iconName: 'sports'),
            ],
            metrics: const [],
            keypoints: const [],
            rules: const [],
            recommendationCategories: const [],
          ),
        ]);
final videoAnalysisHistoryProvider =
    FutureProvider.family<List<VideoAnalysisSession>, Object>(
        (ref, params) async => []);
final videoAnalysisReportProvider =
    FutureProvider.family<VideoAnalysisReport?, String>((ref, String id) async {
  final repo = ref.watch(playerVideoRepositoryProvider);
  return repo.getAnalysisReport(id);
});
