import '../repositories/video_storage_repository.dart';

class UploadVideoUseCase {
  final VideoStorageRepository _storageRepository;

  UploadVideoUseCase(this._storageRepository);

  Future<UploadSessionInfo> createUploadSession({
    required String userId,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
  }) {
    return _storageRepository.createUploadSession(
      userId: userId,
      fileName: fileName,
      mimeType: mimeType,
      sizeBytes: sizeBytes,
    );
  }

  Stream<double> uploadVideo({
    required UploadSessionInfo uploadSession,
    required String filePath,
  }) {
    return _storageRepository.uploadVideo(
      uploadSession: uploadSession,
      filePath: filePath,
    );
  }
}
