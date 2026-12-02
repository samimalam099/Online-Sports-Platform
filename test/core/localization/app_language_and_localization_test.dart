import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/localization/app_language.dart';
import 'package:sports_platform/core/localization/app_localizations.dart';
import 'package:sports_platform/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:sports_platform/features/organizer/presentation/widgets/organizer_sidebar.dart';
import 'package:sports_platform/features/partner_dashboards/presentation/pages/workspace_selection_page.dart';

Widget _localizedHarness(Locale locale, Widget child) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  const nonEnglishCodes = ['hi', 'mr', 'bn', 'gu', 'ta', 'te', 'pa'];

  group('AppLanguage tests', () {
    test('contains all 8 supported languages', () {
      expect(AppLanguage.supportedLanguages.length, 8);
      final codes = AppLanguage.supportedLanguages.map((l) => l.code).toSet();
      expect(
        codes,
        containsAll(['en', ...nonEnglishCodes]),
      );
      expect(AppLocalizations.supportedLocales.length, 8);
    });

    test('fromCode returns exact language and falls back to en for unknown', () {
      expect(AppLanguage.fromCode('hi').name, 'Hindi');
      expect(AppLanguage.fromCode('mr').nativeName, 'मराठी');
      expect(AppLanguage.fromCode('ta').nativeName, 'தமிழ்');
      expect(AppLanguage.fromCode('unknown_xyz').code, 'en');
    });

    test('fromLocale correctly maps all supported locales', () {
      for (final lang in AppLanguage.supportedLanguages) {
        expect(AppLanguage.fromLocale(Locale(lang.code)).code, lang.code);
      }
    });
  });

  group('AppLocalizations dictionary & parity tests', () {
    test('translates core keys across all 8 languages', () {
      final en = AppLocalizations(const Locale('en'));
      expect(en.translate('home'), 'Home');
      expect(en.translate('settings_title'), 'Settings & Preferences');
      expect(en.translate('events'), 'My Events');
      expect(en.translate('registrations'), 'Team Approvals');
      expect(en.translate('grounds_academies'), 'Ground & Academies');

      for (final code in nonEnglishCodes) {
        final loc = AppLocalizations(Locale(code));
        expect(loc.translate('home').trim(), isNotEmpty,
            reason: 'home missing for $code');
        expect(loc.translate('events').trim(), isNotEmpty,
            reason: 'events missing for $code');
        expect(loc.translate('registrations').trim(), isNotEmpty,
            reason: 'registrations missing for $code');
        expect(loc.translate('grounds_academies').trim(), isNotEmpty,
            reason: 'grounds_academies missing for $code');
        expect(loc.translate('policy_summary_terms').trim(), isNotEmpty,
            reason: 'policy_summary_terms missing for $code');
        expect(loc.translate('home'), isNot('Home'),
            reason: 'home remained English for $code');
      }
    });

    test('maintains 100% key parity across core and extended dictionaries', () {
      final enCoreKeys =
          AppLocalizations.coreTranslations['en']?.keys.toSet() ?? {};
      expect(enCoreKeys, isNotEmpty);

      final referenceExtraKeys =
          AppLocalizations.extraTranslations['hi']?.keys.toSet() ?? {};
      expect(referenceExtraKeys.length, greaterThan(3000));

      for (final code in nonEnglishCodes) {
        final coreMap =
            AppLocalizations.coreTranslations[code] ?? const <String, String>{};
        final extraMap = AppLocalizations.extraTranslations[code] ??
            const <String, String>{};

        // Every extended dictionary must match the exact key set
        expect(
          extraMap.keys.toSet(),
          equals(referenceExtraKeys),
          reason: 'Extended dictionary key mismatch for $code',
        );

        // Every core English key must resolve in coreMap or extraMap
        for (final key in enCoreKeys) {
          final val = coreMap[key] ?? extraMap[key];
          expect(
            val != null && val.trim().isNotEmpty,
            isTrue,
            reason: 'Core key "$key" missing or empty in $code',
          );
        }

        // Every extra dictionary entry must be non-empty and preserve placeholders
        final phRegex = RegExp(r'\{([A-Za-z_][A-Za-z0-9_]*)\}');
        extraMap.forEach((key, val) {
          expect(val.trim(), isNotEmpty, reason: 'Empty value for "$key" in $code');
          final expectedPhs =
              phRegex.allMatches(key).map((m) => m.group(0)!).toSet();
          for (final ph in expectedPhs) {
            expect(
              val.contains(ph),
              isTrue,
              reason: 'Placeholder $ph dropped for "$key" in $code: "$val"',
            );
          }
        });
      }
    });

    test('supports literal English reverse mapping and parameterized args', () {
      for (final code in nonEnglishCodes) {
        final loc = AppLocalizations(Locale(code));
        // 'Home' matches core EN value for 'home'
        expect(loc.translate('Home'), equals(loc.translate('home')));

        final deletedMsg = loc.translate(
          'Event "{title}" deleted successfully!',
          {'title': 'Premier Cup'},
        );
        expect(deletedMsg, contains('Premier Cup'));
        expect(deletedMsg, isNot(contains('{title}')));
      }
    });

    test('falls back to key when unknown key is requested', () {
      final mr = AppLocalizations(const Locale('mr'));
      expect(mr.translate('non_existent_key_xyz'), 'non_existent_key_xyz');
    });

    test('translates all 32 canonical sports, categories, casing variants & args', () {
      const sports = [
        'Cricket', 'Football', 'Badminton', 'Tennis', 'Basketball',
        'Volleyball', 'Table Tennis', 'Kabaddi', 'Kho-Kho', 'Hockey',
        'Pickleball', 'Squash', 'Swimming', 'Athletics', 'Boxing', 'MMA',
        'Wrestling', 'Handball', 'Rugby', 'Padel', 'Chess', 'Cycling',
        'Skating', 'Archery', 'Shooting', 'Snooker', 'Golf', 'Gymnastics',
        'Esports', 'Fitness', 'Yoga', 'Multi-Sport',
      ];
      for (final code in nonEnglishCodes) {
        final loc = AppLocalizations(Locale(code));
        for (final sport in sports) {
          final translated = loc.translate(sport);
          expect(
            translated.trim(),
            isNotEmpty,
            reason: 'Empty translation for sport $sport in $code',
          );
          expect(
            translated,
            isNot(equals(sport)),
            reason: 'Sport "$sport" remained untranslated in $code',
          );
          // Case-insensitive & hyphen-tolerant lookup
          expect(
            loc.translate(sport.toLowerCase()),
            equals(translated),
            reason: 'Lowercase lookup mismatch for $sport in $code',
          );
          expect(
            loc.translate(sport.toUpperCase()),
            equals(translated),
            reason: 'Uppercase lookup mismatch for $sport in $code',
          );
        }
        // Sport args inside interpolated phrases also translate cleanly
        final eco = loc.translate('Explore {sport} Ecosystem', {'sport': 'Swimming'});
        expect(eco, contains(loc.translate('Swimming')));
        expect(eco, isNot(contains('Swimming')));
      }
    });
  });

  group('Localized widget rendering across languages', () {
    testWidgets('WorkspaceSelectionPage localizes UI across non-English locales',
        (WidgetTester tester) async {
      for (final code in ['hi', 'mr', 'ta', 'bn']) {
        final loc = AppLocalizations(Locale(code));
        final expectedTitle = loc.translate('Choose Workspace');
        final expectedPlayerApp = loc.translate('Player App');
        expect(expectedTitle, isNot('Choose Workspace'));

        await tester.pumpWidget(
          _localizedHarness(Locale(code), const WorkspaceSelectionPage()),
        );
        await tester.pumpAndSettle();

        expect(find.text(expectedTitle), findsOneWidget,
            reason: 'Choose Workspace not translated in $code');
        expect(find.text(expectedPlayerApp), findsOneWidget,
            reason: 'Player App not translated in $code');
      }
    });

    testWidgets('AdminDashboardPage localizes headers & metrics in non-English',
        (WidgetTester tester) async {
      for (final code in ['hi', 'gu', 'te']) {
        final loc = AppLocalizations(Locale(code));
        final expectedHeader = loc.translate('Sports Platform Admin');
        final expectedMetrics = loc.translate('Platform Overview Metrics');
        expect(expectedHeader, isNot('Sports Platform Admin'));

        await tester.pumpWidget(
          _localizedHarness(Locale(code), AdminDashboardPage(key: ValueKey(code))),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text(expectedHeader), findsOneWidget,
            reason: 'Admin title not translated in $code');
        expect(find.text(expectedMetrics), findsOneWidget,
            reason: 'Platform Overview Metrics not translated in $code');
      }
    });

    testWidgets('OrganizerSidebar translates every nav tab without raw keys',
        (WidgetTester tester) async {
      for (final code in nonEnglishCodes) {
        final loc = AppLocalizations(Locale(code));
        await tester.pumpWidget(
          _localizedHarness(
            Locale(code),
            SizedBox(
              width: 260,
              height: 800,
              child: OrganizerSidebar(
                activeTab: 'dashboard',
                onSelectTab: (_) {},
                onLogout: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(loc.translate('events')), findsOneWidget,
            reason: 'events tab missing in $code');
        expect(find.text(loc.translate('registrations')), findsOneWidget,
            reason: 'registrations tab missing in $code');
        expect(find.text('events'), findsNothing);
        expect(find.text('registrations'), findsNothing);
      }
    });
  });
}
