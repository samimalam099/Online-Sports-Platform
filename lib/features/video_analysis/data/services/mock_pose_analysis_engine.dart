import '../../domain/services/pose_analysis_engine.dart';

class MockPoseAnalysisEngine implements PoseAnalysisEngine {
  @override
  Future<List<PoseFrame>> detectPose(String videoRef) async {
    final frames = <PoseFrame>[];
    for (int i = 0; i < 30; i++) {
      final time = Duration(milliseconds: i * 200);
      frames.add(
        PoseFrame(
          timestamp: time,
          keypoints: const [
            Keypoint(name: 'head', x: 0.5, y: 0.2, confidence: 0.95),
            Keypoint(name: 'left_shoulder', x: 0.4, y: 0.35, confidence: 0.92),
            Keypoint(name: 'right_shoulder', x: 0.6, y: 0.35, confidence: 0.93),
            Keypoint(name: 'left_elbow', x: 0.35, y: 0.45, confidence: 0.89),
            Keypoint(name: 'right_elbow', x: 0.65, y: 0.45, confidence: 0.91),
            Keypoint(name: 'left_wrist', x: 0.3, y: 0.55, confidence: 0.88),
            Keypoint(name: 'right_wrist', x: 0.7, y: 0.25, confidence: 0.90),
            Keypoint(name: 'left_hip', x: 0.45, y: 0.55, confidence: 0.94),
            Keypoint(name: 'right_hip', x: 0.55, y: 0.55, confidence: 0.94),
            Keypoint(name: 'left_knee', x: 0.45, y: 0.75, confidence: 0.91),
            Keypoint(name: 'right_knee', x: 0.55, y: 0.75, confidence: 0.92),
            Keypoint(name: 'left_ankle', x: 0.45, y: 0.9, confidence: 0.90),
            Keypoint(name: 'right_ankle', x: 0.55, y: 0.9, confidence: 0.90),
          ],
        ),
      );
    }
    return frames;
  }

  @override
  Future<Map<String, List<Keypoint>>> trackKeypoints(
      List<PoseFrame> frames) async {
    final map = <String, List<Keypoint>>{};
    for (final f in frames) {
      for (final kp in f.keypoints) {
        map.putIfAbsent(kp.name, () => []).add(kp);
      }
    }
    return map;
  }

  @override
  Future<Map<String, double>> calculateMotion(List<PoseFrame> frames) async {
    return {
      'avgVelocity': 4.2,
      'peakAcceleration': 12.8,
      'consistencyScore': 0.89,
    };
  }
}
