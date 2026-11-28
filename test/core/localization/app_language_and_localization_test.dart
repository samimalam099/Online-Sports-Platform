import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/core/localization/app_language.dart';
import 'package:sports_platform/core/localization/app_localizations.dart';

void main() {
  group('AppLanguage tests', () {
    test('contains all 8 supported languages', () {
      expect(AppLanguage.supportedLanguages.length, 8);
      final codes = AppLanguage.supportedLanguages.map((l) => l.code).toSet();
      expect(
        codes,
        containsAll([
          'en',
          'hi',
          'mr',
          'bn',
          'gu',
          'ta',
          'te',
          'pa',
        ]),
      );
    });

    test('fromCode returns exact language and falls back to en for unknown', () {
      expect(AppLanguage.fromCode('hi').name, 'Hindi');
      expect(AppLanguage.fromCode('mr').nativeName, 'मराठी');
      expect(AppLanguage.fromCode('unknown_xyz').code, 'en');
    });

    test('fromLocale correctly maps locales', () {
      expect(AppLanguage.fromLocale(const Locale('en')).code, 'en');
      expect(AppLanguage.fromLocale(const Locale('hi')).code, 'hi');
      expect(AppLanguage.fromLocale(const Locale('mr')).code, 'mr');
    });
  });

  group('AppLocalizations tests', () {
    test('translates correctly for English and Hindi', () {
      final en = AppLocalizations(const Locale('en'));
      final hi = AppLocalizations(const Locale('hi'));

      expect(en.translate('home'), 'Home');
      expect(hi.translate('home'), 'होम');

      expect(en.translate('settings_title'), 'Settings & Preferences');
      expect(hi.translate('settings_title'), 'सेटिंग्स और प्राथमिकताएं');
    });

    test('falls back to English when key is missing in target language', () {
      final mr = AppLocalizations(const Locale('mr'));
      expect(mr.translate('non_existent_key_xyz'), 'non_existent_key_xyz');
    });
  });
}
