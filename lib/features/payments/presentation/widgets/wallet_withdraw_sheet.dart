import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/user_wallet.dart';
import '../../data/services/wallet_security_service.dart';
import '../providers/payment_providers.dart';
import '../utils/upi_utils.dart';
import 'wallet_pin_dialog.dart';

import '../../../../core/localization/app_localizations.dart';
class WalletWithdrawSheet {
  static void show(
    BuildContext context,
    WidgetRef ref,
    UserWallet wallet,
  ) {
    final amountController = TextEditingController();
    final holderController = TextEditingController();
    final accNumController = TextEditingController();
    final ifscController = TextEditingController();
    final bankNameController = TextEditingController();
    final upiController = TextEditingController();
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          final bankAccountsAsync = ref.watch(userBankAccountsProvider);

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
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
                        Icons.arrow_circle_up_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Text(ctx.tr('Withdraw to Bank'), style: AppTypography.heading2),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ctx.tr('Available to withdraw: ₹{toStringAsFixed}. Min: ₹100.', {'toStringAsFixed': '${wallet.balance.toStringAsFixed(2)}'}),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 6),
                        child: Text(
                          '₹',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 0, minHeight: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      labelText: ctx.tr('Withdrawal Amount'),
                      suffixIcon: TextButton(
                        onPressed: () {
                          setModalState(() {
                            amountController.text =
                                wallet.balance.toStringAsFixed(0);
                          });
                        },
                        child: Text(ctx.tr('All')),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Saved bank accounts or manual entry
                  bankAccountsAsync.when(
                    data: (accounts) {
                      if (accounts.isNotEmpty) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ctx.tr('Select Verified Bank Account'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...accounts.map(
                              (acc) => Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.account_balance_rounded,
                                    color: AppColors.primary,
                                  ),
                                  title: Text(
                                    '${acc.bankName} (${acc.accountNumber})',
                                  ),
                                  subtitle: Text(
                                    ctx.tr('{accountHolderName} • IFSC: {ifscCode}', {'accountHolderName': '${acc.accountHolderName}', 'ifscCode': '${acc.ifscCode}'}),
                                  ),
                                  onTap: () {
                                    setModalState(() {
                                      holderController.text =
                                          acc.accountHolderName;
                                      accNumController.text = acc.accountNumber;
                                      ifscController.text = acc.ifscCode;
                                      bankNameController.text = acc.bankName;
                                      if (acc.upiId != null) {
                                        upiController.text = acc.upiId!;
                                      }
                                    });
                                  },
                                ),
                              ),
                            ),
                            const Divider(height: 20),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),

                  // Bank details fields
                  Text(
                    ctx.tr('Bank Account Details'),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: holderController,
                    decoration: InputDecoration(
                      labelText: ctx.tr('Account Holder Name'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: accNumController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: ctx.tr('Bank Account Number'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ifscController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: ctx.tr('IFSC Code'),
                            hintText: ctx.tr('SBIN0001234'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: bankNameController,
                          decoration: InputDecoration(
                            labelText: ctx.tr('Bank Name'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: upiController,
                    onChanged: (_) => setModalState(() {}),
                    decoration: InputDecoration(
                      labelText: ctx.tr('UPI ID (Optional for fast payout)'),
                      hintText: ctx.tr('player@upi (e.g. mobile@paytm or name@ybl)'),
                      prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                  Builder(
                    builder: (_) {
                      final detected = UpiUtils.detectUpiApp(upiController.text);
                      if (detected == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Row(
                          children: [
                            Icon(detected.icon, size: 14, color: detected.brandColor),
                            const SizedBox(width: 4),
                            Text(
                              ctx.tr('Payout destination: {name} ({bankOrProvider})', {'name': '${detected.name}', 'bankOrProvider': '${detected.bankOrProvider}'}),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: detected.brandColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Submit Withdrawal
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final amt =
                                  double.tryParse(amountController.text) ?? 0;
                              if (amt < 100) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ctx.tr('Minimum withdrawal amount is ₹100'),
                                    ),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }
                              if (amt > wallet.balance) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ctx.tr('Withdrawal amount (₹{amt}) exceeds available balance (₹{toStringAsFixed})', {'amt': '$amt', 'toStringAsFixed': '${wallet.balance.toStringAsFixed(2)}'}),
                                    ),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }
                              final hasValidBank =
                                  accNumController.text.trim().isNotEmpty &&
                                      ifscController.text.trim().isNotEmpty;
                              final hasValidUpi =
                                  upiController.text.trim().isNotEmpty &&
                                      upiController.text.contains('@');

                              if (!hasValidBank && !hasValidUpi) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ctx.tr('Please enter Bank Account & IFSC, or a valid UPI ID (e.g. name@upi)'),
                                    ),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }

                              setModalState(() => isSubmitting = true);

                              // Check if PIN is configured/required
                              final secService = ref.read(walletSecurityServiceProvider);
                              final userId = ref.read(activeUserIdProvider);
                              final isPinSet = await secService.isPinSet(userId: userId);

                              String? enteredPin;
                              if (isPinSet && context.mounted) {
                                enteredPin = await WalletPinDialog.requestPin(
                                  context,
                                  ref,
                                  amount: amt,
                                  title: 'Authorize Withdrawal',
                                  subtitle:
                                      'Enter your 4-digit Wallet PIN to proceed with ₹${amt.toStringAsFixed(2)} withdrawal',
                                );
                                if (enteredPin == null) {
                                  if (context.mounted) {
                                    setModalState(() => isSubmitting = false);
                                  }
                                  return;
                                }
                              }

                              try {
                                final actions = ref.read(walletActionsProvider);
                                await actions.requestWithdrawal(
                                  amount: amt,
                                  accountHolderName:
                                      holderController.text.trim().isNotEmpty
                                          ? holderController.text.trim()
                                          : (hasValidUpi
                                              ? 'UPI Beneficiary'
                                              : 'Player'),
                                  accountNumber:
                                      accNumController.text.trim().isNotEmpty
                                          ? accNumController.text.trim()
                                          : null,
                                  ifscCode: ifscController.text
                                          .trim()
                                          .isNotEmpty
                                      ? ifscController.text.trim().toUpperCase()
                                      : null,
                                  bankName:
                                      bankNameController.text.trim().isNotEmpty
                                          ? bankNameController.text.trim()
                                          : null,
                                  upiId: upiController.text.trim().isNotEmpty
                                      ? upiController.text.trim()
                                      : null,
                                  pin: enteredPin,
                                );

                                if (ctx.mounted) Navigator.pop(ctx);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ctx.tr('Withdrawal request for ₹{toStringAsFixed} submitted successfully! Funds reserved.', {'toStringAsFixed': '${amt.toStringAsFixed(2)}'}),
                                      ),
                                      backgroundColor: AppColors.primaryGreen,
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (modalContext.mounted) {
                                  setModalState(() => isSubmitting = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ctx.tr('Withdrawal request failed: {e}', {'e': '$e'}),
                                      ),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              }
                            },
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              ctx.tr('Request Withdrawal'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
