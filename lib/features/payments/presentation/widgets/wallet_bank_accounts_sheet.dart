import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';

class WalletBankAccountsSheet {
  static void show(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (consumerCtx, ref, _) {
            final accountsAsync = ref.watch(userBankAccountsProvider);

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_balance_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Saved Bank Accounts',
                            style: AppTypography.heading2,
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: AppColors.primaryGreen,
                        ),
                        tooltip: 'Add New Account',
                        onPressed: () => showAddBankAccountDialog(context, ref),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  accountsAsync.when(
                    data: (accounts) {
                      if (accounts.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Center(
                            child: Column(
                              children: [
                                const Text('No saved bank accounts yet.'),
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      showAddBankAccountDialog(context, ref),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Bank Account'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: accounts.map((acc) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(
                                Icons.account_balance,
                                color: AppColors.primary,
                              ),
                              title: Text(
                                '${acc.bankName} (•••• ${acc.accountNumber.length > 4 ? acc.accountNumber.substring(acc.accountNumber.length - 4) : acc.accountNumber})',
                              ),
                              subtitle: Text(
                                '${acc.accountHolderName} • IFSC: ${acc.ifscCode}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  await ref
                                      .read(walletActionsProvider)
                                      .deleteBankAccount(acc.id);
                                },
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Text('Error loading accounts: $err'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static void showAddBankAccountDialog(BuildContext context, WidgetRef ref) {
    final holder = TextEditingController();
    final acc = TextEditingController();
    final ifsc = TextEditingController();
    final bank = TextEditingController(text: 'State Bank of India');
    final upi = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Add Bank Account'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: holder,
                decoration: const InputDecoration(
                  labelText: 'Account Holder Name',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: acc,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Account Number',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ifsc,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'IFSC Code',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bank,
                decoration: const InputDecoration(
                  labelText: 'Bank Name',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: upi,
                decoration: const InputDecoration(
                  labelText: 'UPI ID (Optional)',
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (holder.text.isEmpty ||
                  acc.text.isEmpty ||
                  ifsc.text.isEmpty) {
                return;
              }
              await ref.read(walletActionsProvider).addBankAccount(
                    accountHolderName: holder.text.trim(),
                    accountNumber: acc.text.trim(),
                    ifscCode: ifsc.text.trim().toUpperCase(),
                    bankName: bank.text.trim(),
                    upiId: upi.text.trim().isNotEmpty ? upi.text.trim() : null,
                    isDefault: true,
                  );
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
            },
            child: const Text('Save Account'),
          ),
        ],
      ),
    );
  }
}
