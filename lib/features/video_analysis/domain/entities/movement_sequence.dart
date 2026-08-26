import 'pose_data.dart';
import 'video_analysis_enums.dart';

class MovementSequence {
  final double startTimeSeconds;
  final double endTimeSeconds;
  final List<PoseFrame> frames;
  final double confidence;
  final MovementType movementType;

  const MovementSequence({
    required this.startTimeSeconds,
    required this.endTimeSeconds,
    required this.frames,
    required this.confidence,
    required this.movementType,
  });
}
