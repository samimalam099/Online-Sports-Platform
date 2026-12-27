import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/localization/app_localizations.dart';
import '../providers/payment_providers.dart';
import '../../data/services/wallet_security_service.dart';

class WalletSecuritySettingsSheet {
  static String _readableError(Object e) {
    if (e is AppException) return e.message;
    return e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  }

  static void show(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _WalletSecuritySheetBody(parentContext: context, ref: ref),
    );
  }

  static Future<bool?> promptRemovePin(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final pinController = TextEditingController();
    final secService = ref.read(walletSecurityServiceProvider);
    final userId = ref.read(activeUserIdProvider);
    bool isBusy = false;
    String? errorText;

    return showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            ctx.tr('Remove Security PIN'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ctx.tr('Enter your current 4-digit PIN to remove wallet PIN protection.'),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  letterSpacing: 8,
                  fontWeight: FontWeight.bold,
                ),
                onChanged: (_) {
                  if (errorText != null) setDialogState(() => errorText = null);
                },
                decoration: InputDecoration(
                  counterText: '',
                  labelText: ctx.tr('Current 4-Digit PIN'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              if (errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  errorText!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isBusy ? null : () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('Cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: isBusy
                  ? null
                  : () async {
                      final pin = pinController.text.trim();
                      if (pin.length != 4) {
                        setDialogState(
                          () => errorText = ctx.tr('Please enter your 4-digit current PIN'),
                        );
                        return;
                      }
                      setDialogState(() {
                        isBusy = true;
                        errorText = null;
                      });
                      try {
                        await secService.removePin(pin: pin, userId: userId);
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() {
                            isBusy = false;
                            errorText = _readableError(e);
                          });
                        }
                      }
                    },
              child: isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(ctx.tr('Remove PIN')),
            ),
          ],
        ),
      ),
    );
  }

  static Future<bool?> promptSetNewPin(
    BuildContext context,
    WidgetRef ref, {
    bool isChanging = false,
  }) async {
    final oldPinController = TextEditingController();
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    final secService = ref.read(walletSecurityServiceProvider);
    final userId = ref.read(activeUserIdProvider);
    bool isBusy = false;
    String? errorText;

    return showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            isChanging
                ? ctx.tr('Change 4-Digit Wallet PIN')
                : ctx.tr('Set 4-Digit Wallet PIN'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isChanging
                      ? ctx.tr('Enter your current PIN and choose a new 4-digit PIN.')
                      : ctx.tr('Choose a 4-digit security PIN to authorize transactions.'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                if (isChanging) ...[
                  TextField(
                    controller: oldPinController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      letterSpacing: 8,
                      fontWeight: FontWeight.bold,
                    ),
                    onChanged: (_) {
                      if (errorText != null) setDialogState(() => errorText = null);
                    },
                    decoration: InputDecoration(
                      counterText: '',
                      labelText: ctx.tr('Current 4-Digit PIN'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  autofocus: !isChanging,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  onChanged: (_) {
                    if (errorText != null) setDialogState(() => errorText = null);
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: isChanging
                        ? ctx.tr('New 4-Digit PIN')
                        : ctx.tr('Enter 4-Digit PIN'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  onChanged: (_) {
                    if (errorText != null) setDialogState(() => errorText = null);
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: isChanging
                        ? ctx.tr('Confirm New PIN')
                        : ctx.tr('Confirm 4-Digit PIN'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorText!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isBusy ? null : () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('Cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: isBusy
                  ? null
                  : () async {
                      final oldPin = oldPinController.text.trim();
                      final p1 = pinController.text.trim();
                      final p2 = confirmController.text.trim();

                      if (isChanging && oldPin.length != 4) {
                        setDialogState(
                          () => errorText = ctx.tr('Please enter your 4-digit current PIN'),
                        );
                        return;
                      }
                      if (p1.length != 4 || p1 != p2) {
                        setDialogState(
                          () => errorText = ctx.tr('PINs do not match or are not 4 digits'),
                        );
                        return;
                      }

                      setDialogState(() {
                        isBusy = true;
                        errorText = null;
                      });
                      try {
                        await secService.setPin(
                          p1,
                          oldPin: isChanging ? oldPin : null,
                          userId: userId,
                        );
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() {
                            isBusy = false;
                            errorText = _readableError(e);
                          });
                        }
                      }
                    },
              child: isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(ctx.tr('Save PIN')),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletSecuritySheetBody extends StatefulWidget {
  final BuildContext parentContext;
  final WidgetRef ref;

  const _WalletSecuritySheetBody({
    required this.parentContext,
    required this.ref,
  });

  @override
  State<_WalletSecuritySheetBody> createState() =>
      _WalletSecuritySheetBodyState();
}

class _WalletSecuritySheetBodyState extends State<_WalletSecuritySheetBody> {
  bool _loading = true;
  bool _isPinSet = false;
  bool _requireWithdraw = true;
  bool _requireHighValue = false;
  String? _statusMessage;
  bool _statusIsError = false;

  WalletSecurityService get _secService =>
      widget.ref.read(walletSecurityServiceProvider);
  String get _userId => widget.ref.read(activeUserIdProvider);

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final results = await Future.wait([
      _secService.isPinSet(userId: _userId),
      _secService.requirePinForWithdrawals(),
      _secService.requirePinForHighValue(),
    ]);
    if (!mounted) return;
    setState(() {
      _isPinSet = results[0];
      _requireWithdraw = results[1];
      _requireHighValue = results[2];
      _loading = false;
    });
  }

  void _showBanner(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _statusIsError = isError;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withAlpha(100),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.shield_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        context.tr('Wallet PIN Security'),
                        style: AppTypography.heading2,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr('Hardware-encrypted PIN protection for withdrawals and high-value wallet debits.'),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: (_statusIsError
                                ? AppColors.error
                                : AppColors.primaryGreen)
                            .withAlpha(25),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: (_statusIsError
                                  ? AppColors.error
                                  : AppColors.primaryGreen)
                              .withAlpha(90),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _statusIsError
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 16,
                            color: _statusIsError
                                ? AppColors.error
                                : AppColors.primaryGreen,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _statusIsError
                                    ? AppColors.error
                                    : AppColors.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      _isPinSet
                          ? Icons.lock_rounded
                          : Icons.lock_open_rounded,
                      color: _isPinSet ? AppColors.primaryGreen : Colors.grey,
                    ),
                    title: Text(
                      _isPinSet
                          ? context.tr('4-Digit PIN Configured')
                          : context.tr('No PIN Set'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      _isPinSet
                          ? context.tr('Your wallet is protected on this device')
                          : context.tr('Set a PIN to secure your wallet funds'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: OutlinedButton(
                      onPressed: () async {
                        final ok =
                            await WalletSecuritySettingsSheet.promptSetNewPin(
                          context,
                          widget.ref,
                          isChanging: _isPinSet,
                        );
                        if (ok == true) {
                          final wasChange = _isPinSet;
                          setState(() => _isPinSet = true);
                          _showBanner(
                            wasChange
                                ? 'Wallet PIN changed successfully!'
                                : 'Wallet PIN set successfully!',
                          );
                        }
                      },
                      child: Text(
                        _isPinSet
                            ? context.tr('Change PIN')
                            : context.tr('Set PIN'),
                      ),
                    ),
                  ),
                  if (_isPinSet) ...[
                    const Divider(height: 24),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.tr('Require PIN for Withdrawals'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        context.tr('Requires 4-digit PIN authorization for bank payouts'),
                        style: const TextStyle(fontSize: 11),
                      ),
                      value: _requireWithdraw,
                      onChanged: (val) async {
                        setState(() => _requireWithdraw = val);
                        await _secService.setRequirePinForWithdrawals(val);
                        _showBanner(
                          val
                              ? 'PIN enabled for withdrawals'
                              : 'PIN disabled for withdrawals',
                        );
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.tr('Require PIN for Large Spends (> ₹1,000)'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        context.tr('Requires authorization for booking payments over ₹1,000'),
                        style: const TextStyle(fontSize: 11),
                      ),
                      value: _requireHighValue,
                      onChanged: (val) async {
                        setState(() => _requireHighValue = val);
                        await _secService.setRequirePinForHighValue(val);
                        _showBanner(
                          val
                              ? 'PIN required only for spends above ₹1,000'
                              : 'PIN required for all wallet spends',
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      onPressed: () async {
                        final removed =
                            await WalletSecuritySettingsSheet.promptRemovePin(
                          context,
                          widget.ref,
                        );
                        if (removed == true) {
                          setState(() {
                            _isPinSet = false;
                            _requireWithdraw = true;
                            _requireHighValue = false;
                          });
                          _showBanner('Wallet PIN removed successfully!');
                        }
                      },
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(context.tr('Remove Security PIN')),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
