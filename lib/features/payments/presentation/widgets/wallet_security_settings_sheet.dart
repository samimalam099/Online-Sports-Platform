import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../data/services/wallet_security_service.dart';
import '../providers/payment_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class WalletSecuritySettingsSheet {
  static void show(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final secService = ref.read(walletSecurityServiceProvider);

            return FutureBuilder<Map<String, dynamic>>(
              future: Future.wait([
                secService.isPinSet(),
                secService.isPinEnabled(),
                secService.requirePinForWithdrawals(),
                secService.requirePinForHighValue(),
              ]).then(
                (results) => {
                  'isPinSet': results[0],
                  'isPinEnabled': results[1],
                  'requireWithdraw': results[2],
                  'requireHighValue': results[3],
                },
              ),
              builder: (bCtx, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final data = snapshot.data!;
                final isPinSet = data['isPinSet'] as bool;
                final requireWithdraw = data['requireWithdraw'] as bool;
                final requireHighValue = data['requireHighValue'] as bool;

                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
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
                            ctx.tr('Wallet PIN Security'),
                            style: AppTypography.heading2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ctx.tr('Hardware-encrypted PIN protection for withdrawals and high-value wallet debits.'),
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          isPinSet
                              ? Icons.lock_rounded
                              : Icons.lock_open_rounded,
                          color:
                              isPinSet ? AppColors.primaryGreen : Colors.grey,
                        ),
                        title: Text(
                          isPinSet ? ctx.tr('4-Digit PIN Configured') : ctx.tr('No PIN Set'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          isPinSet
                              ? ctx.tr('Your wallet is protected on this device')
                              : ctx.tr('Set a PIN to secure your wallet funds'),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: OutlinedButton(
                          onPressed: () async {
                            final success = await promptSetNewPin(context, ref, isChanging: isPinSet);
                            if (success == true) {
                              setModalState(() {});
                            }
                          },
                          child: Text(isPinSet ? ctx.tr('Change PIN') : ctx.tr('Set PIN')),
                        ),
                      ),
                      if (isPinSet) ...[
                        const Divider(height: 24),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            ctx.tr('Require PIN for Withdrawals'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            ctx.tr('Requires 4-digit PIN authorization for bank payouts'),
                            style: TextStyle(fontSize: 11),
                          ),
                          value: requireWithdraw,
                          onChanged: (val) async {
                            await secService.setRequirePinForWithdrawals(val);
                            setModalState(() {});
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            ctx.tr('Require PIN for Large Spends (> ₹1,000)'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            ctx.tr('Requires authorization for booking payments over ₹1,000'),
                            style: TextStyle(fontSize: 11),
                          ),
                          value: requireHighValue,
                          onChanged: (val) async {
                            await secService.setRequirePinForHighValue(val);
                            setModalState(() {});
                          },
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          onPressed: () async {
                            final removed = await promptRemovePin(context, ref);
                            if (removed == true) {
                              setModalState(() {});
                            }
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: Text(ctx.tr('Remove Security PIN')),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  static Future<bool?> promptRemovePin(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final pinController = TextEditingController();
    final secService = ref.read(walletSecurityServiceProvider);
    final userId = ref.read(activeUserIdProvider);

    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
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
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                letterSpacing: 8,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                counterText: '',
                labelText: ctx.tr('Current 4-Digit PIN'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final pin = pinController.text.trim();
              if (pin.length != 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ctx.tr('Please enter your 4-digit current PIN')),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }
              try {
                await secService.removePin(pin: pin, userId: userId);
                if (ctx.mounted) Navigator.pop(ctx, true);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.tr('Wallet PIN removed successfully!')),
                      backgroundColor: AppColors.primaryGreen,
                    ),
                  );
                }
              } catch (e) {
                final msg = e.toString().replaceFirst(RegExp(r'^Exception: '), '');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(msg),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: Text(ctx.tr('Remove PIN')),
          ),
        ],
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
    bool isResetMode = false;

    return showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            isChanging && !isResetMode ? ctx.tr('Change 4-Digit Wallet PIN') : ctx.tr('Set 4-Digit Wallet PIN'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isChanging && !isResetMode
                      ? ctx.tr('Enter your current PIN and choose a new 4-digit PIN.')
                      : ctx.tr('Choose a 4-digit security PIN to authorize transactions.'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                if (isChanging && !isResetMode) ...[
                  TextField(
                    controller: oldPinController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      letterSpacing: 8,
                      fontWeight: FontWeight.bold,
                    ),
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
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: isChanging && !isResetMode ? ctx.tr('New 4-Digit PIN') : ctx.tr('Enter 4-Digit PIN'),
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
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: isChanging && !isResetMode ? ctx.tr('Confirm New PIN') : ctx.tr('Confirm 4-Digit PIN'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('Cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final oldPin = oldPinController.text.trim();
                final p1 = pinController.text.trim();
                final p2 = confirmController.text.trim();

                if (isChanging && !isResetMode && oldPin.length != 4) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ctx.tr('Please enter your 4-digit current PIN')),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                if (p1.length != 4 || p1 != p2) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ctx.tr('PINs do not match or are not 4 digits')),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                try {
                  await secService.setPin(
                    p1,
                    oldPin: isChanging && !isResetMode ? oldPin : null,
                    reset: isResetMode,
                    userId: userId,
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(ctx.tr('Wallet PIN configured successfully! 🔒')),
                        backgroundColor: AppColors.primaryGreen,
                      ),
                    );
                  }
                } catch (e) {
                  final msg = e.toString().replaceFirst(RegExp(r'^Exception: '), '');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(msg.contains('ValidationError:') || msg.contains('BadRequestException') 
                          ? msg.split(':').last.trim() 
                          : msg),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
              child: Text(ctx.tr('Save PIN')),
            ),
          ],
        ),
      ),
    );
  }
}
