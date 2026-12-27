import '../providers/payment_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../data/services/wallet_security_service.dart';

import '../../../../core/localization/app_localizations.dart';
class WalletPinDialog extends ConsumerStatefulWidget {
  final String title;
  final String subtitle;
  final double? amount;

  const WalletPinDialog({
    super.key,
    required this.title,
    required this.subtitle,
    this.amount,
  });

  /// Prompts for wallet PIN before ANY payment connects to backend.
  /// If user hasn't configured a PIN yet, prompts them to create a 4-digit PIN first.
  /// Returns `true` if authorized, or `false` if user cancels or fails verification.
  static Future<bool> promptPinIfRequired(
    BuildContext context,
    WidgetRef ref, {
    required double amount,
    String? title,
    String? subtitle,
    bool force = false,
  }) async {
    final secService = ref.read(walletSecurityServiceProvider);
    final userId = ref.read(activeUserIdProvider);

    if (!force && secService.isRecentlyAuthorized()) {
      return true;
    }

    if (!context.mounted) return false;

    final isSet = await secService.isPinSet(userId: userId);
    if (!context.mounted) return false;

    // 1. If PIN is not set yet, prompt user to set their 4-digit security PIN first
    if (!isSet) {
      final setupSuccess = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const SetupWalletPinDialog(),
      );
      if (setupSuccess != true) {
        return false;
      }
      return true;
    }

    if (!context.mounted) return false;

    // 2. Respect "Require PIN for Large Spends (> ₹1,000)" toggle when enabled
    if (!force) {
      final requireHighValue = await secService.requirePinForHighValue();
      if (requireHighValue && amount <= 1000) {
        return true;
      }
    }

    if (!context.mounted) return false;

    // 3. Prompt user to enter their 4-digit PIN before proceeding to payment
    final result = await showDialog<dynamic>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WalletPinDialog(
        title: title ?? ctx.tr('Authorize Wallet Payment'),
        subtitle: subtitle ?? ctx.tr('Enter your 4-digit Security PIN to proceed with payment'),
        amount: amount,
      ),
    );

    return result != null && result != false;
  }

  /// Prompts for wallet PIN and returns the verified PIN string, or null if cancelled/failed.
  static Future<String?> requestPin(
    BuildContext context,
    WidgetRef ref, {
    required double amount,
    String? title,
    String? subtitle,
  }) async {
    final secService = ref.read(walletSecurityServiceProvider);
    final userId = ref.read(activeUserIdProvider);

    if (!context.mounted) return null;

    final isSet = await secService.isPinSet(userId: userId);
    if (!context.mounted) return null;

    // 1. If PIN is not set yet, prompt user to set their 4-digit security PIN first
    if (!isSet) {
      final setupSuccess = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const SetupWalletPinDialog(),
      );
      if (setupSuccess != true) {
        return null;
      }
      return secService.lastVerifiedPin;
    }

    if (!context.mounted) return null;

    // 2. Prompt user to enter their 4-digit PIN
    final result = await showDialog<dynamic>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WalletPinDialog(
        title: title ?? ctx.tr('Authorize Withdrawal'),
        subtitle: subtitle ?? ctx.tr('Enter your 4-digit Security PIN to proceed'),
        amount: amount,
      ),
    );

    if (result is String && result.isNotEmpty) {
      return result;
    } else if (result == true) {
      return secService.lastVerifiedPin;
    }
    return null;
  }

  @override
  ConsumerState<WalletPinDialog> createState() => _WalletPinDialogState();
}

class _WalletPinDialogState extends ConsumerState<WalletPinDialog> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _errorMessage;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final pin = _pinController.text.trim();
    if (pin.length != 4) {
      setState(() => _errorMessage = 'Please enter a 4-digit PIN');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    final secService = ref.read(walletSecurityServiceProvider);
    final userId = ref.read(activeUserIdProvider);
    final isValid = await secService.verifyPin(pin, userId: userId);

    if (!mounted) return;

    if (isValid) {
      Navigator.of(context).pop(pin);
    } else {
      setState(() {
        _isVerifying = false;
        _errorMessage = 'Incorrect PIN. Please try again.';
        _pinController.clear();
      });
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: isDark ? const Color(0xFF1E2630) : Colors.white,
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.title,
              style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              widget.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade400 : Colors.black54,
              ),
            ),
            if (widget.amount != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primaryGreen.withAlpha(60)),
                ),
                child: Text(
                  context.tr('Amount: ₹{toStringAsFixed}', {'toStringAsFixed': '${widget.amount!.toStringAsFixed(2)}'}),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            TextField(
              controller: _pinController,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              obscuringCharacter: '●',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                letterSpacing: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
              decoration: InputDecoration(
                counterText: '',
                hintText: '••••',
                hintStyle: TextStyle(
                  fontSize: 28,
                  letterSpacing: 16,
                  color: Colors.grey.shade400,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: _errorMessage != null ? AppColors.error : Colors.grey.shade300,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: _errorMessage != null ? AppColors.error : AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (val) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                }
                if (val.length == 4) {
                  _handleVerify();
                }
              },
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isVerifying ? null : () => Navigator.of(context).pop(false),
          child: Text(context.tr('Cancel')),
        ),
        ElevatedButton(
          onPressed: _isVerifying ? null : _handleVerify,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
          child: _isVerifying
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text(context.tr('Verify & Pay'), style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class SetupWalletPinDialog extends ConsumerStatefulWidget {
  const SetupWalletPinDialog({super.key});

  @override
  ConsumerState<SetupWalletPinDialog> createState() => _SetupWalletPinDialogState();
}

class _SetupWalletPinDialogState extends ConsumerState<SetupWalletPinDialog> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final p1 = _pinController.text.trim();
    final p2 = _confirmController.text.trim();

    if (p1.length != 4) {
      setState(() => _error = 'PIN must be exactly 4 digits');
      return;
    }
    if (p1 != p2) {
      setState(() => _error = 'PINs do not match');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final secService = ref.read(walletSecurityServiceProvider);
    final userId = ref.read(activeUserIdProvider);
    try {
      await secService.setPin(p1, userId: userId);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = e.toString().replaceFirst(RegExp(r'^Exception: '), '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: isDark ? const Color(0xFF1E2630) : Colors.white,
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.tr('Set 4-Digit Security PIN'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              context.tr('Please set a 4-digit security PIN before making payments to authorize transactions.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Colors.grey.shade400 : Colors.black54,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              obscuringCharacter: '●',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                letterSpacing: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
              decoration: InputDecoration(
                counterText: '',
                labelText: context.tr('Enter 4-Digit PIN'),
                hintText: '••••',
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              obscuringCharacter: '●',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                letterSpacing: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
              decoration: InputDecoration(
                counterText: '',
                labelText: context.tr('Confirm 4-Digit PIN'),
                hintText: '••••',
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(context.tr('Cancel')),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
          child: _isSaving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(context.tr('Save PIN & Authorize'), style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
