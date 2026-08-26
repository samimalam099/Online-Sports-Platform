class PoseKeypoint {
  final String name;
  final double x; // Normalized 0.0 to 1.0
  final double y; // Normalized 0.0 to 1.0
  final double? z;
  final double confidence; // 0.0 to 1.0

  const PoseKeypoint({
    required this.name,
    required this.x,
    required this.y,
    this.z,
    required this.confidence,
  });
}

class PoseFrame {
  final double timestampSeconds;
  final List<PoseKeypoint> keypoints;
  final double confidence;

  const PoseFrame({
    required this.timestampSeconds,
    required this.keypoints,
    required this.confidence,
  });
}
