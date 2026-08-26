import '../entities/video_analysis_job.dart';
import '../repositories/video_analysis_repository.dart';

class StartVideoAnalysisUseCase {
  final VideoAnalysisRepository _repository;

  StartVideoAnalysisUseCase(this._repository);

  Future<VideoAnalysisJob> call(String sessionId) {
    return _repository.startAnalysis(sessionId);
  }
}
