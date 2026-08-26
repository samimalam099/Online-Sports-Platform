import 'dart:async';
import '../../domain/entities/video_processing_job.dart';

class MockVideoStorageRepository {
  Future<Map<String, dynamic>> createUploadSession({
    required String playerId,
    required String fileName,
    required int fileSizeBytes,
  }) async {
    final sessionId = 'sess_upl_${DateTime.now().millisecondsSinceEpoch}';
    final signedUrl =
        'https://storage.sportsplatform.com/upload/$sessionId?signature=abc123signed&exp=3600';
    return {
      'sessionId': sessionId,
      'signedUrl': signedUrl,
      'expiresAt':
          DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
    };
  }

  Stream<double> uploadVideo({
    required String sessionId,
    required String filePath,
  }) async* {
    yield 0.2;
    await Future.delayed(const Duration(milliseconds: 150));
    yield 0.5;
    await Future.delayed(const Duration(milliseconds: 150));
    yield 0.8;
    await Future.delayed(const Duration(milliseconds: 150));
    yield 1.0;
  }

  Future<VideoProcessingJob> getUploadStatus(String videoId) async {
    return VideoProcessingJob(
      id: 'job_$videoId',
      videoId: videoId,
      status: JobStatus.completed,
      progress: 1.0,
      startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      completedAt: DateTime.now(),
    );
  }

  Future<void> deleteVideo(String videoId) async {
    // Delete file reference from object storage
  }

  Future<String> getVideoSignedUrl(String videoId) async {
    return 'https://storage.sportsplatform.com/videos/$videoId.mp4?token=signed_exp_9999';
  }
}
