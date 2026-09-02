class Keypoint {
  final String
      name; // 'head', 'left_shoulder', 'right_shoulder', 'left_elbow', 'right_elbow', 'left_wrist', 'right_wrist', 'left_hip', 'right_hip', 'left_knee', 'right_knee', 'left_ankle', 'right_ankle'
  final double x;
  final double y;
  final double confidence;

  const Keypoint({
    required this.name,
    required this.x,
    required this.y,
    required this.confidence,
  });
}

class PoseFrame {
  final Duration timestamp;
  final List<Keypoint> keypoints;

  const PoseFrame({
    required this.timestamp,
    required this.keypoints,
  });
}

abstract class PoseAnalysisEngine {
  Future<List<PoseFrame>> detectPose(String videoRef);
  Future<Map<String, List<Keypoint>>> trackKeypoints(List<PoseFrame> frames);
  Future<Map<String, double>> calculateMotion(List<PoseFrame> frames);
}
