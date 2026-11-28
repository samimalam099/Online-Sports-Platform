import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/academy/domain/entities/academy_membership.dart';
import 'package:sports_platform/features/partner_dashboards/academy/domain/entities/attendance_record.dart';
import 'package:sports_platform/features/partner_dashboards/academy/domain/entities/batch.dart';
import 'package:sports_platform/features/partner_dashboards/academy/presentation/pages/academy_attendance_page.dart';
import 'package:sports_platform/features/partner_dashboards/presentation/providers/partner_providers.dart';

class MockAcademyBatchesNotifier
    extends StateNotifier<AsyncValue<List<Batch>>>
    implements AcademyBatchesNotifier {
  MockAcademyBatchesNotifier()
      : super(const AsyncValue.data([
          Batch(
            id: 'batch_1',
            academyId: 'acad_1',
            sportId: 'cricket',
            name: 'Morning Cricket Batch',
            capacity: 20,
            currentEnrollment: 2,
            schedule: 'Mon, Wed, Fri 07:00-08:30 AM',
            priceInRupees: 2500,
            status: BatchStatus.active,
          ),
        ]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockAcademyAttendanceNotifier
    extends StateNotifier<AsyncValue<List<AttendanceRecord>>>
    implements AcademyAttendanceNotifier {
  MockAcademyAttendanceNotifier() : super(const AsyncValue.data([]));

  @override
  Future<void> loadAttendance(
      {required String academyId, required String batchId}) async {
    state = const AsyncValue.data([]);
  }

  @override
  Future<void> markBulkAttendance({
    required String academyId,
    required String batchId,
    required List<AttendanceRecord> records,
  }) async {
    state = AsyncValue.data(records);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final testOverrides = [
    academyBatchesProvider
        .overrideWith((ref, academyId) => MockAcademyBatchesNotifier()),
    academyAttendanceProvider
        .overrideWith((ref) => MockAcademyAttendanceNotifier()),
    academyMembershipsProvider.overrideWith((ref, academyId) async {
      final now = DateTime.now();
      return [
        AcademyMembership(
          id: 'mem_rohan',
          academyId: academyId,
          playerId: 'player_rohan',
          playerName: 'Rohan Sharma',
          batchId: 'batch_1',
          status: MembershipStatus.active,
          joinedAt: now.subtract(const Duration(days: 30)),
        ),
        AcademyMembership(
          id: 'mem_kabir',
          academyId: academyId,
          playerId: 'player_kabir',
          playerName: 'Kabir Sen',
          batchId: 'batch_1',
          status: MembershipStatus.active,
          joinedAt: now.subtract(const Duration(days: 20)),
        ),
      ];
    }),
  ];

  group('AcademyAttendancePage Widget Tests', () {
    testWidgets('renders attendance title, batch selector, and mark all present button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides,
          child: const MaterialApp(
            home: AcademyAttendancePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Mark Academy Attendance'), findsOneWidget);
      expect(find.text('Mark All Present'), findsOneWidget);
      expect(find.text('Rohan Sharma'), findsOneWidget);
      expect(find.text('Kabir Sen'), findsOneWidget);
    });

    testWidgets('tapping Mark All Present marks students present and shows snackbar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides,
          child: const MaterialApp(
            home: AcademyAttendancePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final markAllBtn = find.text('Mark All Present');
      expect(markAllBtn, findsOneWidget);

      await tester.tap(markAllBtn);
      await tester.pumpAndSettle();

      expect(find.text('All students marked present!'), findsOneWidget);
    });
  });
}
