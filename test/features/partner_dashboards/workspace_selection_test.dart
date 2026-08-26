import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/presentation/pages/workspace_selection_page.dart';

void main() {
  group('WorkspaceSelectionPage Widget Tests', () {
    testWidgets('renders Choose Workspace title and partner role tiles',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WorkspaceSelectionPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Choose Workspace'), findsOneWidget);
      expect(find.text('Player App'), findsOneWidget);
      expect(find.text('Academy Owner / Manager'), findsOneWidget);
      expect(find.text('Coach Workspace'), findsOneWidget);
      expect(find.text('Tournament Organizer'), findsOneWidget);
    });
  });
}
