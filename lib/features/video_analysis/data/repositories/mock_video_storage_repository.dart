import 'dart:async';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/entities/video_asset.dart';
import '../../domain/repositories/video_storage_repository.dart';
import '../datasources/video_analysis_local_data_source.dart';

class MockVideoStorageRepository implements VideoStorageRepository {
  final VideoAnalysisLocalDataSource _dataSource;

  MockVideoStorageRepository(this._dataSource);

  @override
  Future<UploadSessionInfo> createUploadSession({
    required String userId,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
  }) async {
    final uploadId = 'upload_${DateTime.now().millisecondsSinceEpoch}';
    final storageRef = 'storage/videos/$userId/$uploadId-$fileName';
    final signedUrl =
        'https://storage.sportsplatform.com/upload/$uploadId?token=sec_abc123';

    final asset = VideoAsset(
      id: uploadId,
      userId: userId,
      storageReference: storageRef,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      durationSeconds: 15.0,
      width: 1920,
      height: 1080,
      thumbnailReference: 'assets/images/video_thumbnail_placeholder.jpg',
      uploadStatus: UploadStatus.selecting,
      createdAt: DateTime.now(),
    );

    await _dataSource.saveAsset(asset);

    return UploadSessionInfo(
      uploadId: uploadId,
      signedUploadUrl: signedUrl,
      storageReference: storageRef,
    );
  }

  @override
  Stream<double> uploadVideo({
    required UploadSessionInfo uploadSession,
    required String filePath,
  }) async* {
    final asset = await _dataSource.getAssetById(uploadSession.uploadId);
    if (asset != null) {
      await _dataSource
          .saveAsset(asset.copyWith(uploadStatus: UploadStatus.uploading));
    }

    final steps = [0.0, 0.25, 0.50, 0.75, 1.0];
    for (final progress in steps) {
      yield progress;
      await Future.delayed(const Duration(milliseconds: 150));
    }

    if (asset != null) {
      await _dataSource
          .saveAsset(asset.copyWith(uploadStatus: UploadStatus.uploaded));
    }
  }

  @override
  Future<VideoAsset> getVideo(String videoId) async {
    final asset = await _dataSource.getAssetById(videoId);
    if (asset == null) {
      throw Exception('Video asset $videoId not found');
    }
    return asset;
  }

  @override
  Future<void> deleteVideo(String videoId) async {
    final asset = await _dataSource.getAssetById(videoId);
    if (asset != null) {
      await _dataSource
          .saveAsset(asset.copyWith(uploadStatus: UploadStatus.cancelled));
    }
  }

  @override
  Future<String> getThumbnail(String videoId) async {
    final asset = await getVideo(videoId);
    return asset.thumbnailReference;
  }
}
