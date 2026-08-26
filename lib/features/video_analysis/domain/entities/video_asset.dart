import 'video_analysis_enums.dart';

class VideoAsset {
  final String id;
  final String userId;
  final String storageReference;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final double durationSeconds;
  final int width;
  final int height;
  final String thumbnailReference;
  final UploadStatus uploadStatus;
  final DateTime createdAt;

  const VideoAsset({
    required this.id,
    required this.userId,
    required this.storageReference,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.durationSeconds,
    required this.width,
    required this.height,
    required this.thumbnailReference,
    required this.uploadStatus,
    required this.createdAt,
  });

  VideoAsset copyWith({
    UploadStatus? uploadStatus,
    String? storageReference,
    String? thumbnailReference,
  }) {
    return VideoAsset(
      id: id,
      userId: userId,
      storageReference: storageReference ?? this.storageReference,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      durationSeconds: durationSeconds,
      width: width,
      height: height,
      thumbnailReference: thumbnailReference ?? this.thumbnailReference,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      createdAt: createdAt,
    );
  }
}
