import '../entities/video_analysis_report.dart';
import '../repositories/video_analysis_repository.dart';

class GetAnalysisResultUseCase {
  final VideoAnalysisRepository _repository;

  GetAnalysisResultUseCase(this._repository);

  Future<VideoAnalysisReport> call(String sessionId) {
    return _repository.getAnalysisResult(sessionId);
  }
}
