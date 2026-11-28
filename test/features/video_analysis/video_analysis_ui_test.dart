import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/sports/domain/entities/sport_category.dart';
import 'package:sports_platform/features/sports/domain/entities/sport_entity.dart';
import 'package:sports_platform/features/sports/presentation/providers/sports_providers.dart';
import 'package:sports_platform/features/video_analysis/presentation/pages/video_analysis_home_page.dart';

void main() {
  group('VideoAnalysisHomePage Widget Tests', () {
    testWidgets('renders AI Video Analysis header and Upload Video button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            allSportsProvider.overrideWith((ref) async => [
                  const SportEntity(
                    id: 'cricket',
                    name: 'Cricket',
                    slug: 'cricket',
                    iconName: 'sports_cricket',
                    description: 'Cricket',
                    categories: [SportCategory.team],
                    popularityScore: 100,
                  ),
                ]),
          ],
          child: const MaterialApp(
            home: VideoAnalysisHomePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('AI Performance Analysis'), findsOneWidget);
      expect(find.text('Upload Video'), findsOneWidget);
      expect(find.text('Supported Sports'), findsOneWidget);
    });
  });
}
