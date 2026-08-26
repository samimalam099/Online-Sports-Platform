import 'dart:math';
import '../../domain/entities/movement_sequence.dart';
import '../../domain/entities/pose_data.dart';
import '../../domain/entities/video_analysis_enums.dart';
import '../../domain/services/pose_analysis_service.dart';

class MockPoseAnalysisService implements PoseAnalysisService {
  @override
  Future<List<PoseFrame>> extractPose({
    required String videoStorageReference,
    required double sampleRateFps,
  }) async {
    final frames = <PoseFrame>[];
    const totalDuration = 10.0;
    final totalFrames = (totalDuration * sampleRateFps).toInt();

    for (int i = 0; i < totalFrames; i++) {
      final t = i / sampleRateFps;
      final wave = sin(t * pi);

      frames.add(PoseFrame(
        timestampSeconds: t,
        keypoints: [
          PoseKeypoint(
              name: 'head', x: 0.5, y: 0.2 + (wave * 0.05), confidence: 0.95),
          PoseKeypoint(
              name: 'left_shoulder', x: 0.4, y: 0.35, confidence: 0.92),
          PoseKeypoint(
              name: 'right_shoulder', x: 0.6, y: 0.35, confidence: 0.93),
          PoseKeypoint(
              name: 'left_elbow',
              x: 0.35,
              y: 0.45 + (wave * 0.1),
              confidence: 0.89),
          PoseKeypoint(
              name: 'right_elbow',
              x: 0.65,
              y: 0.45 - (wave * 0.1),
              confidence: 0.91),
          PoseKeypoint(
              name: 'left_wrist',
              x: 0.3,
              y: 0.55 + (wave * 0.15),
              confidence: 0.88),
          PoseKeypoint(
              name: 'right_wrist',
              x: 0.7,
              y: 0.25 - (wave * 0.15),
              confidence: 0.90),
          PoseKeypoint(name: 'hip', x: 0.5, y: 0.55, confidence: 0.94),
          PoseKeypoint(name: 'left_knee', x: 0.45, y: 0.75, confidence: 0.91),
          PoseKeypoint(name: 'right_knee', x: 0.55, y: 0.75, confidence: 0.92),
          PoseKeypoint(name: 'left_ankle', x: 0.45, y: 0.9, confidence: 0.90),
          PoseKeypoint(name: 'right_ankle', x: 0.55, y: 0.9, confidence: 0.90),
        ],
        confidence: 0.92,
      ));
    }

    return frames;
  }

  @override
  Future<List<MovementSequence>> trackMovement({
    required List<PoseFrame> frames,
    required String sportId,
  }) async {
    MovementType mType;
    switch (sportId.toLowerCase()) {
      case 'cricket':
        mType = MovementType.swing;
        break;
      case 'tennis':
        mType = MovementType.serve;
        break;
      case 'football':
        mType = MovementType.kick;
        break;
      case 'badminton':
        mType = MovementType.swing;
        break;
      case 'basketball':
        mType = MovementType.jump;
        break;
      default:
        mType = MovementType.stride;
        break;
    }

    return [
      MovementSequence(
        startTimeSeconds: 1.0,
        endTimeSeconds: 6.0,
        frames: frames,
        confidence: 0.93,
        movementType: mType,
      ),
    ];
  }

  @override
  Map<String, double> calculateAngles({
    required PoseFrame frame,
    required List<String> jointPairs,
  }) {
    final angles = <String, double>{};
    for (final pair in jointPairs) {
      angles[pair] = 142.5; // Demo angle calculation in degrees
    }
    return angles;
  }

  @override
  Map<String, double> calculateTemporalMetrics({
    required MovementSequence sequence,
  }) {
    final duration = sequence.endTimeSeconds - sequence.startTimeSeconds;
    return {
      'movementDuration': duration,
      'peakVelocityTime': sequence.startTimeSeconds + (duration * 0.6),
      'movementConsistency': 0.88,
    };
  }
}
