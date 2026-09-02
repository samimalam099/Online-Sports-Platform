abstract class VideoUploadService {
  Future<String> prepareUpload({
    required String ownerId,
    required String fileName,
    required int fileSize,
    required String mimeType,
  });

  Future<bool> uploadChunk({
    required String uploadSessionId,
    required int chunkIndex,
    required List<int> chunkData,
  });

  Future<String> completeUpload({
    required String uploadSessionId,
  });

  Future<void> cancelUpload({
    required String uploadSessionId,
  });
}
