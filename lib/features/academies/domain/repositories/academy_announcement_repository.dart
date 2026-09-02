import '../../../../core/utils/result.dart';
import '../entities/academy_announcement.dart';

abstract class AcademyAnnouncementRepository {
  Future<Result<List<AcademyAnnouncement>>> getAnnouncementsForAcademy(
      String academyId);
  Future<Result<AcademyAnnouncement>> createAnnouncement({
    required String academyId,
    required String title,
    required String content,
    required String createdBy,
  });
}
