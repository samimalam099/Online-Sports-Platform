import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/academies/data/repositories/academy_announcement_repository_impl.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_review_repository_impl.dart';

void main() {
  group('Coach Reviews & Academy Announcements Tests', () {
    late AcademyManagementLocalDataSource dataSource;
    late CoachReviewRepositoryImpl reviewRepo;
    late AcademyAnnouncementRepositoryImpl announcementRepo;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
      reviewRepo = CoachReviewRepositoryImpl(dataSource);
      announcementRepo = AcademyAnnouncementRepositoryImpl(dataSource);
    });

    test('addCoachReview creates published review for coach', () async {
      final res = await reviewRepo.addCoachReview(
        coachId: 'coach_1',
        userId: 'usr_101',
        rating: 5.0,
        comment: 'Excellent technical guidance on backhand clears!',
      );

      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull!.rating, equals(5.0));

      final listRes = await reviewRepo.getReviewsForCoach('coach_1');
      expect(listRes.isSuccess, isTrue);
      expect(listRes.dataOrNull!.length, greaterThanOrEqualTo(1));
    });

    test('createAnnouncement publishes announcement for academy members',
        () async {
      final res = await announcementRepo.createAnnouncement(
        academyId: 'academy_101',
        title: 'Monsoon Fitness Schedule',
        content: 'Morning indoor agility sessions start at 6:30 AM.',
        createdBy: 'academy_owner_1',
      );

      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull!.title, equals('Monsoon Fitness Schedule'));

      final listRes =
          await announcementRepo.getAnnouncementsForAcademy('academy_101');
      expect(listRes.isSuccess, isTrue);
      expect(listRes.dataOrNull!.length, greaterThanOrEqualTo(2));
    });
  });
}
