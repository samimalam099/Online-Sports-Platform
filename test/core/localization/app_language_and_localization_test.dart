import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/localization/app_language.dart';
import 'package:sports_platform/core/localization/app_localizations.dart';

void main() {
  group('AppLanguage tests', () {
    test('contains all 10 supported languages', () {
      expect(AppLanguage.supportedLanguages.length, 10);
      final codes = AppLanguage.supportedLanguages.map((l) => l.code).toSet();
      expect(
        codes,
        containsAll([
          'en',
          'hi',
          'hinglish',
          'mr',
          'bn',
          'gu',
          'ta',
          'te',
          'pa',
          'es',
        ]),
      );
    });

    test('fromCode returns exact language and falls back to en for unknown', () {
      expect(AppLanguage.fromCode('hi').name, 'Hindi');
      expect(AppLanguage.fromCode('hinglish').name, 'Hinglish');
      expect(AppLanguage.fromCode('mr').nativeName, 'मराठी');
      expect(AppLanguage.fromCode('unknown_xyz').code, 'en');
    });

    test('fromLocale correctly maps locales including Hinglish', () {
      expect(AppLanguage.fromLocale(const Locale('en', 'IN')).code, 'hinglish');
      expect(AppLanguage.fromLocale(const Locale('hi')).code, 'hi');
      expect(AppLanguage.fromLocale(const Locale('es')).code, 'es');
    });
  });

  group('AppLocalizations tests', () {
    test('translates correctly for English, Hindi and Hinglish', () {
      final en = AppLocalizations(const Locale('en'));
      final hi = AppLocalizations(const Locale('hi'));
      final hinglish = AppLocalizations(const Locale('en', 'IN'));

      expect(en.translate('home'), 'Home');
      expect(hi.translate('home'), 'होम');
      expect(hinglish.translate('home'), 'Home');

      expect(en.translate('settings_title'), 'Settings & Preferences');
      expect(hi.translate('settings_title'), 'सेटिंग्स और प्राथमिकताएं');
      expect(hinglish.translate('settings_title'), 'Settings aur Preferences');
    });

    test('falls back to English when key is missing in target language', () {
      final es = AppLocalizations(const Locale('es'));
      // A key not specifically in Spanish dictionary falls back to English
      expect(es.translate('yet_to_bat'), 'Yet to bat');
    });

    test('translates partner and organizer dashboard keys correctly', () {
      final en = AppLocalizations(const Locale('en'));
      final hi = AppLocalizations(const Locale('hi'));
      final hinglish = AppLocalizations(const Locale('en', 'IN'));
      final mr = AppLocalizations(const Locale('mr'));

      expect(en.translate('organizer_hub'), 'Organizer Hub');
      expect(hi.translate('organizer_hub'), 'आयोजक हब');
      expect(hinglish.translate('organizer_hub'), 'Organizer Hub');
      expect(mr.translate('organizer_hub'), 'आयोजक हब');

      expect(en.translate('ground_academies_hub'), 'Ground & Academies');
      expect(hi.translate('ground_academies_hub'), 'मैदान और अकादमियां');
      expect(hinglish.translate('ground_academies_hub'), 'Ground & Academies');
      expect(mr.translate('ground_academies_hub'), 'मैदान आणि अकादमी');
    });
  });
}
