import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_pose_analysis_service.dart';

void main() {
  group('MockPoseAnalysisService Computer Vision Tests', () {
    late MockPoseAnalysisService poseService;

    setUp(() {
      poseService = MockPoseAnalysisService();
    });

    test('extractPose extracts normalized pose keypoint frames', () async {
      final frames = await poseService.extractPose(
        videoStorageReference: 'storage/videos/test.mp4',
        sampleRateFps: 10.0,
      );

      expect(frames.isNotEmpty, isTrue);
      final firstFrame = frames.first;
      expect(firstFrame.keypoints.any((k) => k.name == 'head'), isTrue);
      expect(firstFrame.keypoints.any((k) => k.name == 'right_wrist'), isTrue);
      expect(firstFrame.confidence, greaterThan(0.8));
    });

    test('trackMovement identifies movement sequence', () async {
      final frames = await poseService.extractPose(
        videoStorageReference: 'storage/videos/test.mp4',
        sampleRateFps: 10.0,
      );

      final sequences = await poseService.trackMovement(
        frames: frames,
        sportId: 'tennis',
      );

      expect(sequences.isNotEmpty, isTrue);
      expect(sequences.first.confidence, greaterThan(0.9));
    });
  });
}
