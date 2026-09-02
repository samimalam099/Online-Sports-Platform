import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/academy_announcement.dart';
import '../../domain/repositories/academy_announcement_repository.dart';
import '../datasources/academy_management_local_data_source.dart';

class AcademyAnnouncementRepositoryImpl
    implements AcademyAnnouncementRepository {
  final AcademyManagementLocalDataSource _dataSource;

  AcademyAnnouncementRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<AcademyAnnouncement>>> getAnnouncementsForAcademy(
      String academyId) async {
    try {
      final list = await _dataSource.getAnnouncements(academyId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<AcademyAnnouncement>> createAnnouncement({
    required String academyId,
    required String title,
    required String content,
    required String createdBy,
  }) async {
    try {
      final ann = await _dataSource.createAnnouncement(
        academyId: academyId,
        title: title,
        content: content,
        createdBy: createdBy,
      );
      return Result.success(ann);
    } catch (e) {
      return Result.failure(UIErrorFailure(message: e.toString()));
    }
  }
}
