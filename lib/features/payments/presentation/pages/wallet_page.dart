import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/user_wallet.dart';
import '../providers/payment_providers.dart';
import '../widgets/wallet_add_money_sheet.dart';
import '../widgets/wallet_pin_dialog.dart';
import '../widgets/wallet_balance_card.dart';
import '../widgets/wallet_bank_accounts_sheet.dart';
import '../widgets/wallet_financial_summary_card.dart';
import '../widgets/wallet_security_settings_sheet.dart';
import '../widgets/wallet_transaction_card.dart';
import '../widgets/wallet_transaction_detail_modal.dart';
import '../widgets/wallet_transfer_sheet.dart';
import '../widgets/wallet_withdraw_sheet.dart';
import '../widgets/wallet_withdrawals_history_sheet.dart';

class WalletPage extends ConsumerStatefulWidget {
  const WalletPage({super.key});

  @override
  ConsumerState<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends ConsumerState<WalletPage> {
  String _selectedFilter = 'ALL'; // ALL, ADDED, SPENT, REFUND, WITHDRAWAL

  @override
  Widget build(BuildContext context) {
    final walletAsync = ref.watch(userWalletProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Playxera Wallet'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_edu_rounded),
            tooltip: 'Withdrawal Requests',
            onPressed: () => WalletWithdrawalsHistorySheet.show(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            tooltip: 'Wallet Security PIN',
            onPressed: () => WalletSecuritySettingsSheet.show(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_rounded),
            tooltip: 'Saved Bank Accounts',
            onPressed: () => WalletBankAccountsSheet.show(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(userWalletProvider);
              ref.invalidate(userBankAccountsProvider);
              ref.invalidate(userWithdrawalsProvider);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userWalletProvider);
          ref.invalidate(userBankAccountsProvider);
          await ref.read(userWalletProvider.future);
        },
        child: walletAsync.when(
          data: (wallet) => _buildWalletContent(context, wallet, isDark),
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (err, stack) => Center(
            child: Padding(
              padding: AppSpacing.insetAllLg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppColors.error,
                  ),
                  AppSpacing.gapMd,
                  Text(
                    'Failed to load wallet: $err',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  AppSpacing.gapMd,
                  ElevatedButton.icon(
                    onPressed: () => ref.invalidate(userWalletProvider),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWalletContent(
    BuildContext context,
    UserWallet wallet,
    bool isDark,
  ) {
    final filteredTransactions = _filterTransactions(wallet.transactions);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.insetAllMd,
      children: [
        // 1. High-Tech Wallet Balance Card
        WalletBalanceCard(wallet: wallet),
        AppSpacing.gapMd,

        // Low Balance Warning Banner
        if (wallet.balance < 200) ...[
          _buildLowBalanceBanner(context, wallet.balance, isDark),
          AppSpacing.gapMd,
        ],

        // 2. Action Buttons Row
        _buildActionButtons(context, wallet),
        AppSpacing.gapMd,

        // Quick shortcut row: My Withdrawals & Security PIN
        _buildQuickUtilityRow(context, isDark),
        AppSpacing.gapLg,

        // 3. Financial Metrics Summary Row
        WalletFinancialSummaryCard(wallet: wallet, isDark: isDark),
        AppSpacing.gapLg,

        // 4. Transaction Ledger Section Header & Filter Tabs
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Ledger Transactions', style: AppTypography.heading3),
            Text(
              '${filteredTransactions.length} recorded',
              style: AppTypography.caption
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        AppSpacing.gapSm,
        _buildFilterChips(),
        AppSpacing.gapMd,

        // 5. Transaction List
        if (filteredTransactions.isEmpty)
          _buildEmptyTransactionState(context)
        else
          ...filteredTransactions.map(
            (tx) => WalletTransactionCard(
              transaction: tx,
              isDark: isDark,
              onTap: () =>
                  WalletTransactionDetailModal.show(context, tx, isDark),
            ),
          ),
        AppSpacing.gapXl,
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, UserWallet wallet) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                label: const Text(
                  'Add Money',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                onPressed: () async {
                  final pinOk = await WalletPinDialog.promptPinIfRequired(
                    context,
                    ref,
                    amount: 0,
                    title: 'Authorize Add Money',
                    subtitle: 'Enter your 4-digit Security PIN to proceed with Add Money',
                    force: true,
                  );
                  if (pinOk && context.mounted) {
                    WalletAddMoneySheet.show(context, ref);
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                label: const Text(
                  'Send Money',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                onPressed: () {
                  WalletTransferSheet.show(context, ref, wallet);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.arrow_circle_up_rounded,
              size: 20,
              color: AppColors.primary,
            ),
            label: const Text(
              'Withdraw to Bank Account / UPI',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.primary,
              ),
            ),
            onPressed: () async {
              final pinOk = await WalletPinDialog.promptPinIfRequired(
                context,
                ref,
                amount: 0,
                title: 'Authorize Withdrawal',
                subtitle: 'Enter your 4-digit Security PIN to proceed with Withdrawal',
                force: true,
              );
              if (pinOk && context.mounted) {
                WalletWithdrawSheet.show(context, ref, wallet);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLowBalanceBanner(
    BuildContext context,
    double balance,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.amber.withAlpha(isDark ? 25 : 35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.withAlpha(120)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Low Wallet Balance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Current balance: ₹${balance.toStringAsFixed(2)}. Top up to book smoothly.',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              final pinOk = await WalletPinDialog.promptPinIfRequired(
                context,
                ref,
                amount: 0,
                title: 'Authorize Top Up',
                subtitle: 'Enter your 4-digit Security PIN to proceed with Top Up',
                force: true,
              );
              if (pinOk && context.mounted) {
                WalletAddMoneySheet.show(context, ref);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Top Up',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickUtilityRow(BuildContext context, bool isDark) {
    final withdrawalsAsync = ref.watch(userWithdrawalsProvider);
    final pendingCount = withdrawalsAsync.asData?.value
            .where((w) => w.status.toUpperCase() == 'PENDING')
            .length ??
        0;

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => WalletWithdrawalsHistorySheet.show(context, ref),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.history_edu_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pendingCount > 0
                          ? 'Withdrawals ($pendingCount pending)'
                          : 'Withdrawals Tracker',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: () => WalletSecuritySettingsSheet.show(context, ref),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: AppColors.primaryGreen,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Wallet PIN Security',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'key': 'ALL', 'label': 'All'},
      {'key': 'ADDED', 'label': 'Money Added'},
      {'key': 'SPENT', 'label': 'Payments'},
      {'key': 'TRANSFER', 'label': 'Transfers'},
      {'key': 'REFUND', 'label': 'Refunds'},
      {'key': 'WITHDRAWAL', 'label': 'Withdrawals'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedFilter == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(f['label']!),
              selected: isSelected,
              onSelected: (_) {
                setState(() => _selectedFilter = f['key']!);
              },
              selectedColor: AppColors.primary.withAlpha(30),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : null,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<WalletTransaction> _filterTransactions(
    List<WalletTransaction> allTransactions,
  ) {
    if (_selectedFilter == 'ALL') return allTransactions;
    if (_selectedFilter == 'ADDED') {
      return allTransactions
          .where((t) => t.category == WalletTransactionCategory.addFunds)
          .toList();
    }
    if (_selectedFilter == 'SPENT') {
      return allTransactions
          .where(
            (t) =>
                t.category == WalletTransactionCategory.bookingPayment ||
                t.category == WalletTransactionCategory.tournamentPayment ||
                t.category == WalletTransactionCategory.coachPayment,
          )
          .toList();
    }
    if (_selectedFilter == 'TRANSFER') {
      return allTransactions
          .where((t) => t.category == WalletTransactionCategory.transfer)
          .toList();
    }
    if (_selectedFilter == 'REFUND') {
      return allTransactions
          .where((t) => t.category == WalletTransactionCategory.refund)
          .toList();
    }
    if (_selectedFilter == 'WITHDRAWAL') {
      return allTransactions
          .where((t) => t.category == WalletTransactionCategory.withdrawal)
          .toList();
    }
    return allTransactions;
  }

  Widget _buildEmptyTransactionState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_rounded,
            size: 48,
            color: Colors.grey.withAlpha(120),
          ),
          const SizedBox(height: 12),
          const Text(
            'No transactions found',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'Transactions will appear here when you add money, pay for grounds, or receive refunds.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
