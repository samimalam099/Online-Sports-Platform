import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../network/api_client.dart';
import '../providers/core_providers.dart';
import '../storage/storage_service.dart';
import 'app_language.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final apiClient = ref.watch(apiClientProvider);
  return LocaleNotifier(storage, apiClient);
});

final currentLanguageProvider = Provider<AppLanguage>((ref) {
  final locale = ref.watch(localeProvider);
  return AppLanguage.fromLocale(locale);
});

class LocaleNotifier extends StateNotifier<Locale> {
  final StorageService _storage;
  final ApiClient _apiClient;

  LocaleNotifier(this._storage, this._apiClient) : super(const Locale('en')) {
    _loadLocale();
  }

  void _loadLocale() {
    try {
      final savedCode = _storage.getString(AppConstants.languageKey);
      if (savedCode != null && savedCode.isNotEmpty) {
        final language = AppLanguage.fromCode(savedCode);
        state = language.locale;
      }
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language.locale;
    try {
      await _storage.setString(AppConstants.languageKey, language.code);
    } catch (_) {}

    // Sync to backend user preferences in the background without blocking UI
    _apiClient.patch('/users/me', data: {
      'language': language.code,
      'preferredLanguage': language.code,
    }).then((_) {
      debugPrint('Language preference synced to backend: ${language.code}');
    }).catchError((e) {
      debugPrint('Language preference backend sync handled: $e');
    });
  }
}
