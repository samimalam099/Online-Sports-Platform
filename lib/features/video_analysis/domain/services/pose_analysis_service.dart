import '../entities/movement_sequence.dart';
import '../entities/pose_data.dart';

abstract class PoseAnalysisService {
  Future<List<PoseFrame>> extractPose({
    required String videoStorageReference,
    required double sampleRateFps,
  });

  Future<List<MovementSequence>> trackMovement({
    required List<PoseFrame> frames,
    required String sportId,
  });

  Map<String, double> calculateAngles({
    required PoseFrame frame,
    required List<String> jointPairs,
  });

  Map<String, double> calculateTemporalMetrics({
    required MovementSequence sequence,
  });
}
