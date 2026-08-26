import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/coaches/data/datasources/coach_local_data_source.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_repository_impl.dart';
import 'package:sports_platform/features/coaches/domain/entities/coach_enums.dart';

void main() {
  group('Coach Verification & Report Tests', () {
    late CoachLocalDataSource dataSource;
    late CoachRepositoryImpl repository;

    setUp(() {
      dataSource = CoachLocalDataSource();
      repository = CoachRepositoryImpl(dataSource);
    });

    test('VerificationStatus returns correct label', () {
      expect(VerificationStatus.verified.label, equals('Verified'));
      expect(VerificationStatus.pending.label, equals('Pending Verification'));
    });

    test('reportCoach creates report successfully', () async {
      final success = await repository.reportCoach(
        coachId: 'coach_1',
        userId: 'user_999',
        category: ReportCategory.incorrectInfo,
        description: 'Incorrect certification details listed',
      );

      expect(success, isTrue);
    });
  });
}
