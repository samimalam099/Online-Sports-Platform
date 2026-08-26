import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/video_analysis_local_data_source.dart';
import '../../data/repositories/mock_video_storage_repository.dart';
import '../../data/repositories/sports_analysis_rule_repository_impl.dart';
import '../../data/repositories/video_analysis_repository_impl.dart';
import '../../data/services/mock_pose_analysis_service.dart';
import '../../data/services/mock_video_ai_analysis_service.dart';
import '../../domain/entities/progress_comparison.dart';
import '../../domain/entities/sport_video_analysis_configuration.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_analysis_job.dart';
import '../../domain/entities/video_analysis_report.dart';
import '../../domain/entities/video_analysis_session.dart';
import '../../domain/entities/video_asset.dart';
import '../../domain/repositories/sports_analysis_rule_repository.dart';
import '../../domain/repositories/video_analysis_repository.dart';
import '../../domain/repositories/video_storage_repository.dart';
import '../../domain/services/pose_analysis_service.dart';
import '../../domain/services/video_ai_analysis_service.dart';

// Data Sources & Infrastructure
final videoAnalysisLocalDataSourceProvider =
    Provider<VideoAnalysisLocalDataSource>((ref) {
  return VideoAnalysisLocalDataSource();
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
  return VideoAnalysisRepositoryImpl(
    dataSource: ds,
    poseService: pose,
    aiService: ai,
  );
});

// Selection States
final selectedVideoSportIdProvider = StateProvider<String?>((ref) => 'tennis');
final selectedAnalysisTypeIdProvider = StateProvider<String?>((ref) => 'serve');

// Selected Video State
class SelectedVideoState {
  final String? filePath;
  final String? fileName;
  final int? sizeBytes;
  final double? durationSeconds;
  final String? mimeType;
  final String? videoAssetId;

  const SelectedVideoState({
    this.filePath,
    this.fileName,
    this.sizeBytes,
    this.durationSeconds,
    this.mimeType,
    this.videoAssetId,
  });
}

final selectedVideoStateProvider =
    StateProvider<SelectedVideoState?>((ref) => null);

// Upload Notifier State
class VideoUploadProgressState {
  final UploadStatus status;
  final double progress; // 0.0 to 1.0
  final String? error;
  final VideoAsset? uploadedAsset;

  const VideoUploadProgressState({
    required this.status,
    this.progress = 0.0,
    this.error,
    this.uploadedAsset,
  });
}

class VideoUploadNotifier extends StateNotifier<VideoUploadProgressState> {
  final VideoStorageRepository _storageRepo;

  VideoUploadNotifier(this._storageRepo)
      : super(const VideoUploadProgressState(status: UploadStatus.selecting));

  Future<VideoAsset?> startUpload({
    required String userId,
    required String filePath,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
  }) async {
    try {
      state = const VideoUploadProgressState(
        status: UploadStatus.uploading,
        progress: 0.0,
      );

      final session = await _storageRepo.createUploadSession(
        userId: userId,
        fileName: fileName,
        mimeType: mimeType,
        sizeBytes: sizeBytes,
      );

      await for (final progress in _storageRepo.uploadVideo(
        uploadSession: session,
        filePath: filePath,
      )) {
        state = VideoUploadProgressState(
          status: UploadStatus.uploading,
          progress: progress,
        );
      }

      final asset = await _storageRepo.getVideo(session.uploadId);
      state = VideoUploadProgressState(
        status: UploadStatus.uploaded,
        progress: 1.0,
        uploadedAsset: asset,
      );
      return asset;
    } catch (e) {
      state = VideoUploadProgressState(
        status: UploadStatus.uploadFailed,
        progress: 0.0,
        error: e.toString(),
      );
      return null;
    }
  }

  void cancelUpload() {
    state = const VideoUploadProgressState(
      status: UploadStatus.cancelled,
      progress: 0.0,
    );
  }

  void reset() {
    state = const VideoUploadProgressState(status: UploadStatus.selecting);
  }
}

final videoUploadNotifierProvider =
    StateNotifierProvider<VideoUploadNotifier, VideoUploadProgressState>((ref) {
  final repo = ref.watch(videoStorageRepositoryProvider);
  return VideoUploadNotifier(repo);
});

// Sport Analysis Types Provider
final availableAnalysisTypesProvider =
    FutureProvider.family<List<AnalysisTypeInfo>, String>((ref, sportId) async {
  final repo = ref.watch(sportsAnalysisRuleRepositoryProvider);
  return repo.getAvailableAnalysisTypes(sportId);
});

// Analysis Processing Job Notifier
class AnalysisProcessingNotifier
    extends StateNotifier<AsyncValue<VideoAnalysisJob?>> {
  final VideoAnalysisRepository _repository;

  AnalysisProcessingNotifier(this._repository)
      : super(const AsyncValue.data(null));

  Future<VideoAnalysisJob?> startSessionAndAnalysis({
    required String userId,
    required String sportId,
    required String analysisType,
    required String videoId,
  }) async {
    try {
      state = const AsyncValue.loading();
      final session = await _repository.createSession(
        userId: userId,
        sportId: sportId,
        analysisType: analysisType,
        videoId: videoId,
      );

      final initialJob = await _repository.startAnalysis(session.id);
      state = AsyncValue.data(initialJob);

      // Listen to status stream
      _repository.getAnalysisStatus(initialJob.id).listen((updatedJob) {
        state = AsyncValue.data(updatedJob);
      });

      return initialJob;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}

final analysisProcessingNotifierProvider = StateNotifierProvider<
    AnalysisProcessingNotifier, AsyncValue<VideoAnalysisJob?>>((ref) {
  final repo = ref.watch(videoAnalysisRepositoryProvider);
  return AnalysisProcessingNotifier(repo);
});

// Report Provider
final videoAnalysisReportProvider =
    FutureProvider.family<VideoAnalysisReport, String>((ref, sessionId) async {
  final repo = ref.watch(videoAnalysisRepositoryProvider);
  return repo.getAnalysisResult(sessionId);
});

// History Provider
final videoAnalysisHistoryProvider = FutureProvider.family<
    List<VideoAnalysisSession>,
    ({String? sportId, String? analysisType})>((ref, arg) async {
  final repo = ref.watch(videoAnalysisRepositoryProvider);
  return repo.getHistory(
    userId: 'current_user',
    sportId: arg.sportId,
    analysisType: arg.analysisType,
  );
});

// Progress Comparison Provider
final progressComparisonProvider = FutureProvider.family<ProgressComparison,
    ({String sportId, String analysisType})>((ref, arg) async {
  final repo = ref.watch(videoAnalysisRepositoryProvider);
  return repo.getProgressComparison(
    userId: 'current_user',
    sportId: arg.sportId,
    analysisType: arg.analysisType,
  );
});
