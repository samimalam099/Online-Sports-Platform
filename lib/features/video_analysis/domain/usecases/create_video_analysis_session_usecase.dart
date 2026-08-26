import '../entities/video_analysis_session.dart';
import '../repositories/video_analysis_repository.dart';

class CreateVideoAnalysisSessionUseCase {
  final VideoAnalysisRepository _repository;

  CreateVideoAnalysisSessionUseCase(this._repository);

  Future<VideoAnalysisSession> call({
    required String userId,
    required String sportId,
    required String analysisType,
    required String videoId,
  }) {
    return _repository.createSession(
      userId: userId,
      sportId: sportId,
      analysisType: analysisType,
      videoId: videoId,
    );
  }
}
