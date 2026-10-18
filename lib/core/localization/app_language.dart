import 'package:flutter/material.dart';

class AppLanguage {
  final String code;
  final String name;
  final String nativeName;
  final String flag;
  final Locale locale;

  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
    required this.locale,
  });

  static const List<AppLanguage> supportedLanguages = [
    AppLanguage(
      code: 'en',
      name: 'English',
      nativeName: 'English (US/UK)',
      flag: '🇺🇸',
      locale: Locale('en'),
    ),
    AppLanguage(
      code: 'hi',
      name: 'Hindi',
      nativeName: 'हिन्दी',
      flag: '🇮🇳',
      locale: Locale('hi'),
    ),
    AppLanguage(
      code: 'hinglish',
      name: 'Hinglish',
      nativeName: 'Hinglish (Hindi in English script)',
      flag: '🇮🇳',
      locale: Locale('en', 'IN'),
    ),
    AppLanguage(
      code: 'mr',
      name: 'Marathi',
      nativeName: 'मराठी',
      flag: '🇮🇳',
      locale: Locale('mr'),
    ),
    AppLanguage(
      code: 'bn',
      name: 'Bengali',
      nativeName: 'বাংলা',
      flag: '🇮🇳',
      locale: Locale('bn'),
    ),
    AppLanguage(
      code: 'gu',
      name: 'Gujarati',
      nativeName: 'ગુજરાતી',
      flag: '🇮🇳',
      locale: Locale('gu'),
    ),
    AppLanguage(
      code: 'ta',
      name: 'Tamil',
      nativeName: 'தமிழ்',
      flag: '🇮🇳',
      locale: Locale('ta'),
    ),
    AppLanguage(
      code: 'te',
      name: 'Telugu',
      nativeName: 'తెలుగు',
      flag: '🇮🇳',
      locale: Locale('te'),
    ),
    AppLanguage(
      code: 'pa',
      name: 'Punjabi',
      nativeName: 'ਪੰਜਾਬੀ',
      flag: '🇮🇳',
      locale: Locale('pa'),
    ),
    AppLanguage(
      code: 'es',
      name: 'Spanish',
      nativeName: 'Español',
      flag: '🇪🇸',
      locale: Locale('es'),
    ),
  ];

  static AppLanguage fromCode(String code) {
    return supportedLanguages.firstWhere(
      (lang) => lang.code == code,
      orElse: () => supportedLanguages.first,
    );
  }

  static AppLanguage fromLocale(Locale locale) {
    if (locale.languageCode == 'en' && locale.countryCode == 'IN') {
      return fromCode('hinglish');
    }
    return supportedLanguages.firstWhere(
      (lang) => lang.locale.languageCode == locale.languageCode,
      orElse: () => supportedLanguages.first,
    );
  }
}
