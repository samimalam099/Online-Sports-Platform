import '../../domain/services/video_upload_service.dart';
import '../datasources/video_analysis_local_data_source.dart';

class MockVideoUploadService implements VideoUploadService {
  final VideoAnalysisLocalDataSource _dataSource;

  MockVideoUploadService(this._dataSource);

  @override
  Future<String> prepareUpload({
    required String ownerId,
    required String fileName,
    required int fileSize,
    required String mimeType,
  }) {
    return _dataSource.prepareUpload(ownerId, fileName);
  }

  @override
  Future<bool> uploadChunk({
    required String uploadSessionId,
    required int chunkIndex,
    required List<int> chunkData,
  }) {
    return _dataSource.uploadChunk(uploadSessionId, chunkData);
  }

  @override
  Future<String> completeUpload({
    required String uploadSessionId,
  }) {
    return _dataSource.completeUpload(uploadSessionId);
  }

  @override
  Future<void> cancelUpload({
    required String uploadSessionId,
  }) async {
    await _dataSource.completeUpload(uploadSessionId);
  }
}
