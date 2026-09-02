class VideoCompressionConfig {
  final String resolution; // e.g., '1080p', '720p'
  final int targetBitrateKbps; // e.g., 5000
  final int fps; // e.g., 30 or 60 for sports analysis

  const VideoCompressionConfig({
    this.resolution = '720p',
    this.targetBitrateKbps = 3500,
    this.fps = 30,
  });
}

abstract class VideoProcessingService {
  Future<String> compressVideo({
    required String inputStorageRef,
    VideoCompressionConfig config = const VideoCompressionConfig(),
  });

  Future<String> generateThumbnail({
    required String videoStorageRef,
    Duration timestamp = const Duration(seconds: 1),
  });
}
