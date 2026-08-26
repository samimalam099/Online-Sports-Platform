import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/admin/presentation/pages/admin_dashboard_page.dart';

void main() {
  group('AdminDashboardPage Widget Tests', () {
    testWidgets('renders Sports Platform Admin title and overview metrics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AdminDashboardPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Sports Platform Admin'), findsOneWidget);
      expect(find.text('Platform Overview Metrics'), findsOneWidget);
      expect(find.text('Management Modules'), findsOneWidget);
    });
  });
}
