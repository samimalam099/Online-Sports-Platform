import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/grounds/presentation/pages/venue_owner_dashboard_page.dart';

void main() {
  group('VenueOwnerDashboardPage Slot Management Tests', () {
    testWidgets('renders Ground Owner Hub, date selector chips, and slot matrix',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: VenueOwnerDashboardPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Ground Owner & Turf Hub'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Tomorrow'), findsOneWidget);
      expect(find.text('Daily Slot Matrix'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Online Paid'), findsOneWidget);
      expect(find.text('Walk-in / Blocked'), findsOneWidget);
    });

    testWidgets('tapping an available slot opens quick action modal',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: VenueOwnerDashboardPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find first slot tile and tap it
      final slotTile = find.text('06:00 AM - 07:00 AM');
      expect(slotTile, findsOneWidget);

      await tester.tap(slotTile);
      await tester.pumpAndSettle();

      // Modal bottom sheet should display offline booking and block options
      expect(find.text('Book Offline Walk-in (Phone/Cash)'), findsOneWidget);
      expect(find.text('Block Slot (Maintenance / Rain)'), findsOneWidget);
    });
  });
}
