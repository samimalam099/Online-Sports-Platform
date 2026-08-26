import '../entities/video_analysis_job.dart';
import '../repositories/video_analysis_repository.dart';

class GetAnalysisStatusUseCase {
  final VideoAnalysisRepository _repository;

  GetAnalysisStatusUseCase(this._repository);

  Stream<VideoAnalysisJob> call(String jobId) {
    return _repository.getAnalysisStatus(jobId);
  }
}
