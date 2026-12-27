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
    String payoutMode = 'UPI'; // 'UPI' or 'BANK'
    String? selectedAccountId;
    bool saveForFuture = true;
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
                              (acc) {
                                final isSelected = selectedAccountId == acc.id;
                                final isUpiOnly = acc.upiId != null &&
                                    acc.upiId!.isNotEmpty &&
                                    (acc.bankName == 'UPI' ||
                                        acc.accountNumber.startsWith('UPI:'));
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary.withAlpha(15)
                                        : null,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: ListTile(
                                    dense: true,
                                    leading: Icon(
                                      isUpiOnly
                                          ? Icons.qr_code_2_rounded
                                          : Icons.account_balance_rounded,
                                      color: AppColors.primary,
                                    ),
                                    title: Text(
                                      isUpiOnly
                                          ? 'UPI: ${acc.upiId}'
                                          : '${acc.bankName} (${acc.accountNumber})',
                                    ),
                                    subtitle: Text(
                                      isUpiOnly
                                          ? acc.accountHolderName
                                          : ctx.tr('{accountHolderName} • IFSC: {ifscCode}', {'accountHolderName': acc.accountHolderName, 'ifscCode': acc.ifscCode}),
                                    ),
                                    trailing: isSelected
                                        ? const Icon(Icons.check_circle,
                                            color: AppColors.primary, size: 20)
                                        : null,
                                    onTap: () {
                                      setModalState(() {
                                        selectedAccountId = acc.id;
                                        payoutMode = isUpiOnly ? 'UPI' : 'BANK';
                                        holderController.text =
                                            acc.accountHolderName;
                                        accNumController.text = isUpiOnly
                                            ? ''
                                            : acc.accountNumber;
                                        ifscController.text =
                                            isUpiOnly ? '' : acc.ifscCode;
                                        bankNameController.text =
                                            isUpiOnly ? '' : acc.bankName;
                                        upiController.text = acc.upiId ?? '';
                                      });
                                    },
                                  ),
                                );
                              },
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

                  // Payout Method Toggle (UPI Only vs Bank Account)
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Center(child: Text(ctx.tr('UPI Only (Fast)'))),
                          selected: payoutMode == 'UPI',
                          onSelected: (_) => setModalState(() {
                            payoutMode = 'UPI';
                            selectedAccountId = null;
                          }),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: Center(child: Text(ctx.tr('Bank Account'))),
                          selected: payoutMode == 'BANK',
                          onSelected: (_) => setModalState(() {
                            payoutMode = 'BANK';
                            selectedAccountId = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (payoutMode == 'UPI') ...[
                    TextField(
                      controller: upiController,
                      onChanged: (_) => setModalState(() => selectedAccountId = null),
                      decoration: InputDecoration(
                        labelText: ctx.tr('UPI ID'),
                        hintText: ctx.tr('player@upi (e.g. mobile@paytm or name@ybl)'),
                        prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        isDense: true,
                      ),
                    ),
                  ] else ...[
                    Text(
                      ctx.tr('Bank Account Details'),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: holderController,
                      onChanged: (_) => setModalState(() => selectedAccountId = null),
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
                      onChanged: (_) => setModalState(() => selectedAccountId = null),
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
                            onChanged: (_) => setModalState(() => selectedAccountId = null),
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
                            onChanged: (_) => setModalState(() => selectedAccountId = null),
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
                  ],
                  if (selectedAccountId == null)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: saveForFuture,
                      onChanged: (v) =>
                          setModalState(() => saveForFuture = v ?? true),
                      title: Text(
                        ctx.tr('Save these details for future withdrawals'),
                        style: const TextStyle(fontSize: 12),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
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
                                  double.tryParse(amountController.text.trim()) ?? 0;
                              if (amt <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ctx.tr('Withdrawal amount must be greater than ₹0'),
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
                                      ifscController.text.trim().isNotEmpty &&
                                      bankNameController.text.trim().isNotEmpty;
                              final hasValidUpi =
                                  upiController.text.trim().isNotEmpty &&
                                      upiController.text.contains('@');

                              if ((payoutMode == 'UPI' && !hasValidUpi) ||
                                  (payoutMode == 'BANK' && !hasValidBank)) {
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

                              // Check if PIN is configured and required (client toggle OR server-side PIN enforcement)
                              final secService = ref.read(walletSecurityServiceProvider);
                              final userId = ref.read(activeUserIdProvider);
                              final isPinSet = await secService.isPinSet(userId: userId);
                              final isPinEnabled = await secService.isPinEnabled(userId: userId);
                              final requireWithdrawPin =
                                  await secService.requirePinForWithdrawals();

                              String? enteredPin;
                              if (isPinSet && (requireWithdrawPin || isPinEnabled) && context.mounted) {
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
                                String? bankAccountIdToUse = selectedAccountId;
                                if (bankAccountIdToUse == null && saveForFuture) {
                                  try {
                                    final saved = await actions.addBankAccount(
                                      accountHolderName:
                                          holderController.text.trim().isNotEmpty
                                              ? holderController.text.trim()
                                              : (payoutMode == 'UPI'
                                                  ? 'UPI Beneficiary'
                                                  : 'Player'),
                                      accountNumber: payoutMode == 'BANK'
                                          ? accNumController.text.trim()
                                          : null,
                                      ifscCode: payoutMode == 'BANK'
                                          ? ifscController.text.trim().toUpperCase()
                                          : null,
                                      bankName: payoutMode == 'BANK'
                                          ? bankNameController.text.trim()
                                          : null,
                                      upiId: payoutMode == 'UPI'
                                          ? upiController.text.trim()
                                          : null,
                                    );
                                    bankAccountIdToUse = saved.id;
                                  } catch (_) {}
                                }
                                await actions.requestWithdrawal(
                                  amount: amt,
                                  bankAccountId: bankAccountIdToUse,
                                  accountHolderName:
                                      holderController.text.trim().isNotEmpty
                                          ? holderController.text.trim()
                                          : (hasValidUpi
                                              ? 'UPI Beneficiary'
                                              : 'Player'),
                                  accountNumber:
                                      payoutMode == 'BANK' &&
                                              accNumController.text
                                                  .trim()
                                                  .isNotEmpty
                                          ? accNumController.text.trim()
                                          : null,
                                  ifscCode: payoutMode == 'BANK' &&
                                          ifscController.text.trim().isNotEmpty
                                      ? ifscController.text.trim().toUpperCase()
                                      : null,
                                  bankName: payoutMode == 'BANK' &&
                                          bankNameController.text
                                              .trim()
                                              .isNotEmpty
                                      ? bankNameController.text.trim()
                                      : null,
                                  upiId: payoutMode == 'UPI' &&
                                          upiController.text.trim().isNotEmpty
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
