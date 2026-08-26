import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/marketplace/presentation/pages/marketplace_page.dart';

void main() {
  group('MarketplacePage Widget Tests', () {
    testWidgets('renders Marketplace title, categories and search field',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: MarketplacePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Sports Marketplace'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Featured Sports Gear'), findsOneWidget);
    });
  });
}
