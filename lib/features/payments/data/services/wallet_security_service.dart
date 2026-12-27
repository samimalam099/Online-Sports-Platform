import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

class WalletSecurityService {
  final SecureStorageService _storage;
  final ApiClient? _apiClient;

  String _pinKey([String? userId]) => (userId != null && userId.isNotEmpty)
      ? 'playxera_wallet_pin_hash_$userId'
      : 'playxera_wallet_pin_hash';
  String _enabledKey([String? userId]) => (userId != null && userId.isNotEmpty)
      ? 'playxera_wallet_pin_enabled_$userId'
      : 'playxera_wallet_pin_enabled';
  static const _requireWithdrawKey = 'playxera_wallet_pin_require_withdraw';
  static const _requireHighValueKey = 'playxera_wallet_pin_require_high_val';

  String? _lastVerifiedPin;
  String? get lastVerifiedPin => _lastVerifiedPin;

  WalletSecurityService(this._storage, [this._apiClient]);

  String _hashPin(String pin) {
    final bytes = utf8.encode('playxera_salt_${pin}_secure');
    return base64Encode(bytes);
  }

  Map<String, dynamic> _unwrapData(dynamic res) {
    if (res == null || res is! Map) return {};
    var cur = Map<String, dynamic>.from(res);
    while (cur.containsKey('data') && cur['data'] is Map) {
      cur = Map<String, dynamic>.from(cur['data'] as Map);
    }
    return cur;
  }

  Future<bool> isPinSet({String? userId}) async {
    // Check backend first
    if (_apiClient != null) {
      try {
        final res = await _apiClient.get(
          '/wallet/pin/status',
          queryParameters: userId != null && userId.isNotEmpty ? {'userId': userId} : null,
        );
        final data = _unwrapData(res);
        if (data.containsKey('isPinSet')) {
          final isSet = data['isPinSet'] == true;
          await _storage.write(_enabledKey(userId), isSet ? 'true' : 'false');
          return isSet;
        }
      } catch (e) {
        debugPrint('Backend pin status check fallback: $e');
      }
    }
    final pin = await _storage.read(_pinKey(userId));
    return pin != null && pin.isNotEmpty;
  }

  Future<bool> isPinEnabled({String? userId}) async {
    if (_apiClient != null) {
      try {
        final res = await _apiClient.get(
          '/wallet/pin/status',
          queryParameters: userId != null && userId.isNotEmpty ? {'userId': userId} : null,
        );
        final data = _unwrapData(res);
        if (data.containsKey('isPinEnabled')) {
          return data['isPinEnabled'] == true;
        }
      } catch (_) {}
    }
    final enabled = await _storage.read(_enabledKey(userId));
    return enabled != 'false' && await isPinSet(userId: userId);
  }

  Future<bool> requirePinForWithdrawals() async {
    final val = await _storage.read(_requireWithdrawKey);
    return val != 'false';
  }

  Future<bool> requirePinForHighValue() async {
    final val = await _storage.read(_requireHighValueKey);
    return val == 'true';
  }

  DateTime? _lastAuthorizedAt;

  bool isRecentlyAuthorized({int maxSeconds = 60}) {
    if (_lastAuthorizedAt == null) return false;
    final diff = DateTime.now().difference(_lastAuthorizedAt!).inSeconds;
    return diff >= 0 && diff < maxSeconds;
  }

  void markAuthorized() {
    _lastAuthorizedAt = DateTime.now();
  }

  void resetAuthorization() {
    _lastAuthorizedAt = null;
  }

  Future<void> setPin(String pin, {String? oldPin, bool reset = false, String? userId}) async {
    // 1. Save to backend database
    if (_apiClient != null) {
      try {
        await _apiClient.post(
          '/wallet/pin/set',
          data: {
            'pin': pin,
            if (oldPin != null && oldPin.isNotEmpty) 'oldPin': oldPin,
            if (reset) 'reset': true,
            if (userId != null && userId.isNotEmpty) 'userId': userId,
          },
        );
      } catch (e) {
        debugPrint('Backend setPin error: $e');
        rethrow;
      }
    }

    // 2. Also keep local secure cache
    final hashed = _hashPin(pin);
    await _storage.write(_pinKey(userId), hashed);
    await _storage.write(_enabledKey(userId), 'true');
    await _storage.write(_requireWithdrawKey, 'true');
    _lastVerifiedPin = pin;
    markAuthorized();
  }

  Future<bool> verifyPin(String pin, {String? userId}) async {
    // 1. Verify directly with backend database
    if (_apiClient != null) {
      try {
        final res = await _apiClient.post(
          '/wallet/pin/verify',
          data: {
            'pin': pin,
            if (userId != null && userId.isNotEmpty) 'userId': userId,
          },
        );
        final data = _unwrapData(res);
        if (data['verified'] == true) {
          _lastVerifiedPin = pin;
          markAuthorized();
          return true;
        }
        return false;
      } catch (e) {
        debugPrint('Backend verifyPin error: $e');
        return false;
      }
    }

    // Fallback to local secure storage
    final stored = await _storage.read(_pinKey(userId));
    if (stored == null) return false;
    final ok = stored == _hashPin(pin);
    if (ok) {
      _lastVerifiedPin = pin;
      markAuthorized();
    }
    return ok;
  }

  Future<void> removePin({required String pin, String? userId}) async {
    if (_apiClient != null) {
      await _apiClient.patch(
        '/wallet/pin/settings',
        data: {
          'isPinEnabled': false,
          'removePin': true,
          'pin': pin,
          if (userId != null && userId.isNotEmpty) 'userId': userId,
        },
      );
    }
    await _storage.delete(_pinKey(userId));
    await _storage.delete(_enabledKey(userId));
    await _storage.delete(_requireWithdrawKey);
    await _storage.delete(_requireHighValueKey);
    _lastVerifiedPin = null;
    resetAuthorization();
  }

  Future<void> setPinEnabled(bool enabled, {String? userId}) async {
    if (_apiClient != null) {
      try {
        await _apiClient.patch(
          '/wallet/pin/settings',
          data: {
            'isPinEnabled': enabled,
            if (userId != null && userId.isNotEmpty) 'userId': userId,
          },
        );
      } catch (_) {}
    }
    await _storage.write(_enabledKey(userId), enabled ? 'true' : 'false');
  }

  Future<void> setRequirePinForWithdrawals(bool val) async {
    await _storage.write(_requireWithdrawKey, val ? 'true' : 'false');
  }

  Future<void> setRequirePinForHighValue(bool val) async {
    await _storage.write(_requireHighValueKey, val ? 'true' : 'false');
  }
}

final walletSecurityServiceProvider = Provider<WalletSecurityService>((ref) {
  ref.watch(currentUserProvider.select((u) => u?.id));
  final storage = ref.watch(secureStorageServiceProvider);
  final apiClient = ref.watch(apiClientProvider);
  return WalletSecurityService(storage, apiClient);
});
