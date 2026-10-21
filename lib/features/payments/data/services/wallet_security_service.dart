import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/secure_storage_service.dart';

class WalletSecurityService {
  final SecureStorageService _storage;

  static const _pinKey = 'playxera_wallet_pin_hash';
  static const _enabledKey = 'playxera_wallet_pin_enabled';
  static const _requireWithdrawKey = 'playxera_wallet_pin_require_withdraw';
  static const _requireHighValueKey = 'playxera_wallet_pin_require_high_val';

  WalletSecurityService(this._storage);

  String _hashPin(String pin) {
    // Basic reversible salt hash using dart:convert to securely obscure PIN on device
    final bytes = utf8.encode('playxera_salt_${pin}_secure');
    return base64Encode(bytes);
  }

  Future<bool> isPinSet() async {
    final pin = await _storage.read(_pinKey);
    return pin != null && pin.isNotEmpty;
  }

  Future<bool> isPinEnabled() async {
    final enabled = await _storage.read(_enabledKey);
    return enabled != 'false' && await isPinSet();
  }

  Future<bool> requirePinForWithdrawals() async {
    final val = await _storage.read(_requireWithdrawKey);
    return val != 'false'; // Defaults to true if PIN is set
  }

  Future<bool> requirePinForHighValue() async {
    final val = await _storage.read(_requireHighValueKey);
    return val == 'true'; // Defaults to true when toggled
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

  Future<void> setPin(String pin) async {
    final hashed = _hashPin(pin);
    await _storage.write(_pinKey, hashed);
    await _storage.write(_enabledKey, 'true');
    await _storage.write(_requireWithdrawKey, 'true');
    markAuthorized();
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _storage.read(_pinKey);
    if (stored == null) return false;
    final ok = stored == _hashPin(pin);
    if (ok) {
      markAuthorized();
    }
    return ok;
  }

  Future<void> removePin() async {
    await _storage.delete(_pinKey);
    await _storage.delete(_enabledKey);
    await _storage.delete(_requireWithdrawKey);
    await _storage.delete(_requireHighValueKey);
  }

  Future<void> setPinEnabled(bool enabled) async {
    await _storage.write(_enabledKey, enabled ? 'true' : 'false');
  }

  Future<void> setRequirePinForWithdrawals(bool val) async {
    await _storage.write(_requireWithdrawKey, val ? 'true' : 'false');
  }

  Future<void> setRequirePinForHighValue(bool val) async {
    await _storage.write(_requireHighValueKey, val ? 'true' : 'false');
  }
}

final walletSecurityServiceProvider = Provider<WalletSecurityService>((ref) {
  final storage = ref.watch(secureStorageServiceProvider);
  return WalletSecurityService(storage);
});
