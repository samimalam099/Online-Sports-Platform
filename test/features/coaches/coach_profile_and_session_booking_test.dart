import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/academies/data/datasources/academy_management_local_data_source.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_availability_repository_impl.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_session_repository_impl.dart';

void main() {
  group('Coach Profile & Double Booking Prevention Tests', () {
    late AcademyManagementLocalDataSource dataSource;
    late CoachAvailabilityRepositoryImpl availabilityRepo;
    late CoachSessionRepositoryImpl sessionRepo;

    setUp(() {
      dataSource = AcademyManagementLocalDataSource();
      availabilityRepo = CoachAvailabilityRepositoryImpl(dataSource);
      sessionRepo = CoachSessionRepositoryImpl(dataSource);
    });

    test('getCoachAvailability returns configured day and time slots',
        () async {
      final res = await availabilityRepo.getCoachAvailability('coach_1');
      expect(res.isSuccess, isTrue);
      expect(res.dataOrNull!.length, greaterThanOrEqualTo(2));
    });

    test('bookCoachSession confirms booking and prevents double booking',
        () async {
      final firstRes = await sessionRepo.bookCoachSession(
        coachId: 'coach_1',
        playerId: 'usr_101',
        sportId: 'badminton',
        date: '2026-08-28',
        startTime: '08:00 AM',
        endTime: '09:00 AM',
        price: 800.0,
      );

      expect(firstRes.isSuccess, isTrue);

      final secondRes = await sessionRepo.bookCoachSession(
        coachId: 'coach_1',
        playerId: 'usr_202',
        sportId: 'badminton',
        date: '2026-08-28',
        startTime: '08:00 AM',
        endTime: '09:00 AM',
        price: 800.0,
      );

      expect(secondRes.isFailure, isTrue);
      expect(secondRes.failureOrNull?.message,
          contains('Coach is already booked'));
    });
  });
}
