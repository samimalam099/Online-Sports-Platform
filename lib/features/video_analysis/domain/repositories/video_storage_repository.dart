import '../entities/video_asset.dart';

class UploadSessionInfo {
  final String uploadId;
  final String signedUploadUrl;
  final String storageReference;

  const UploadSessionInfo({
    required this.uploadId,
    required this.signedUploadUrl,
    required this.storageReference,
  });
}

abstract class VideoStorageRepository {
  Future<UploadSessionInfo> createUploadSession({
    required String userId,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
  });

  Stream<double> uploadVideo({
    required UploadSessionInfo uploadSession,
    required String filePath,
  });

  Future<VideoAsset> getVideo(String videoId);
  Future<void> deleteVideo(String videoId);
  Future<String> getThumbnail(String videoId);
}
