import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/video_analysis/data/services/mock_pose_analysis_engine.dart';
import 'package:sports_platform/features/video_analysis/domain/services/sport_video_analyzer.dart';

void main() {
  group('Pose Analysis & Sport Analyzers Tests', () {
    late MockPoseAnalysisEngine poseEngine;

    setUp(() {
      poseEngine = MockPoseAnalysisEngine();
    });

    test(
        'detectPose extracts keypoints for head, shoulders, hips, knees, ankles',
        () async {
      final frames = await poseEngine.detectPose('videos/v1.mp4');
      expect(frames.isNotEmpty, isTrue);
      final keypointNames = frames.first.keypoints.map((k) => k.name).toList();

      expect(keypointNames, contains('head'));
      expect(keypointNames, contains('left_shoulder'));
      expect(keypointNames, contains('left_hip'));
      expect(keypointNames, contains('left_knee'));
      expect(keypointNames, contains('left_ankle'));
    });

    test('CricketVideoAnalyzer includes "Estimated from video" in metric keys',
        () async {
      final analyzer = CricketVideoAnalyzer();
      final frames = await poseEngine.detectPose('videos/v1.mp4');
      final motion = await poseEngine.calculateMotion(frames);

      final result = await analyzer.analyze(
        videoId: 'vid_101',
        frames: frames,
        motionData: motion,
      );

      expect(result.sportId, equals('cricket'));
      expect(result.modelVersion, contains('cricket-pose'));
      expect(
          result.metrics.keys.every((k) => k.contains('Estimated from video')),
          isTrue);
      expect(result.events.isNotEmpty, isTrue);
      expect(result.highlights.isNotEmpty, isTrue);
    });

    test('FootballVideoAnalyzer generates velocity and ball control metrics',
        () async {
      final analyzer = FootballVideoAnalyzer();
      final frames = await poseEngine.detectPose('videos/v1.mp4');
      final motion = await poseEngine.calculateMotion(frames);

      final result = await analyzer.analyze(
        videoId: 'vid_102',
        frames: frames,
        motionData: motion,
      );

      expect(result.sportId, equals('football'));
      expect(
          result.metrics
              .containsKey('Movement Velocity (Estimated from video)'),
          isTrue);
    });
  });
}
