import '../../domain/services/video_processing_service.dart';

class MockVideoProcessingService implements VideoProcessingService {
  @override
  Future<String> compressVideo({
    required String inputStorageRef,
    VideoCompressionConfig config = const VideoCompressionConfig(),
  }) async {
    return 'videos/processed/${inputStorageRef.split('/').last}';
  }

  @override
  Future<String> generateThumbnail({
    required String videoStorageRef,
    Duration timestamp = const Duration(seconds: 1),
  }) async {
    return 'thumbnails/${videoStorageRef.split('/').last}.jpg';
  }
}
