import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/academy/presentation/pages/academy_attendance_page.dart';

void main() {
  group('AcademyAttendancePage Widget Tests', () {
    testWidgets('renders attendance title, batch selector, and mark all present button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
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
        const ProviderScope(
          child: MaterialApp(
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
