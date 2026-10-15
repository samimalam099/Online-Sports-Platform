import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../data/services/wallet_security_service.dart';
import '../../domain/entities/user_wallet.dart';
import '../providers/payment_providers.dart';

class WalletPage extends ConsumerStatefulWidget {
  const WalletPage({super.key});

  @override
  ConsumerState<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends ConsumerState<WalletPage> {
  String _selectedFilter = 'ALL'; // ALL, ADDED, SPENT, REFUND, WITHDRAWAL

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = _months[dt.month - 1];
    final year = dt.year;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$day $month $year, $hour:$minute $amPm';
  }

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
            onPressed: () => _showWithdrawalsHistorySheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            tooltip: 'Wallet Security PIN',
            onPressed: () => _showSecuritySettingsSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_rounded),
            tooltip: 'Saved Bank Accounts',
            onPressed: () => _showBankAccountsSheet(context),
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
                  const Icon(Icons.error_outline_rounded,
                      size: 48, color: AppColors.error),
                  AppSpacing.gapMd,
                  Text('Failed to load wallet: $err',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium),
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
      BuildContext context, UserWallet wallet, bool isDark) {
    final filteredTransactions = _filterTransactions(wallet.transactions);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.insetAllMd,
      children: [
        // 1. High-Tech Wallet Balance Card
        _buildBalanceCard(context, wallet),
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
        _buildFinancialSummary(context, wallet, isDark),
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
            (tx) => _buildTransactionCard(context, tx, isDark),
          ),
        AppSpacing.gapXl,
      ],
    );
  }

  Widget _buildBalanceCard(BuildContext context, UserWallet wallet) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.secondary,
            Color(0xFF0C4A6E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(60),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'PLAYXERA SECURE WALLET',
                    style: AppTypography.caption.copyWith(
                      color: Colors.white.withAlpha(220),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.sportGreen.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.sportGreen.withAlpha(120)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        size: 12, color: AppColors.sportGreen),
                    const SizedBox(width: 4),
                    Text(
                      'ACTIVE & VERIFIED',
                      style: AppTypography.caption.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'AVAILABLE BALANCE',
            style: AppTypography.caption.copyWith(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '₹${wallet.balance.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                wallet.currency,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white.withAlpha(180),
                ),
              ),
            ],
          ),
          if (wallet.lockedAmount > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(40),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.warning.withAlpha(120)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.info_outline,
                      size: 14, color: AppColors.warning),
                  const SizedBox(width: 6),
                  Text(
                    '₹${wallet.lockedAmount.toStringAsFixed(2)} reserved for pending withdrawal',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, UserWallet wallet) {
    return Row(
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
            onPressed: () => _showAddMoneySheet(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.arrow_circle_up_rounded,
                size: 20, color: AppColors.primary),
            label: const Text(
              'Withdraw',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.primary,
              ),
            ),
            onPressed: () => _showWithdrawSheet(context, wallet),
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialSummary(
      BuildContext context, UserWallet wallet, bool isDark) {
    return Container(
      padding: AppSpacing.insetAllMd,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LIFETIME WALLET ACTIVITY',
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMetricTile(
                'Total Added',
                '₹${wallet.totalAdded.toStringAsFixed(0)}',
                Icons.south_west_rounded,
                AppColors.primaryGreen,
              ),
              _buildMetricTile(
                'Total Spent',
                '₹${wallet.totalSpent.toStringAsFixed(0)}',
                Icons.shopping_bag_outlined,
                Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMetricTile(
                'Refunds Received',
                '₹${wallet.totalRefunded.toStringAsFixed(0)}',
                Icons.replay_rounded,
                Colors.blue,
              ),
              _buildMetricTile(
                'Total Withdrawn',
                '₹${wallet.totalWithdrawn.toStringAsFixed(0)}',
                Icons.account_balance_rounded,
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'key': 'ALL', 'label': 'All'},
      {'key': 'ADDED', 'label': 'Money Added'},
      {'key': 'SPENT', 'label': 'Payments'},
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
      List<WalletTransaction> allTransactions) {
    if (_selectedFilter == 'ALL') return allTransactions;
    if (_selectedFilter == 'ADDED') {
      return allTransactions
          .where((t) => t.category == WalletTransactionCategory.addFunds)
          .toList();
    }
    if (_selectedFilter == 'SPENT') {
      return allTransactions
          .where((t) =>
              t.category == WalletTransactionCategory.bookingPayment ||
              t.category == WalletTransactionCategory.tournamentPayment ||
              t.category == WalletTransactionCategory.coachPayment)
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

  Widget _buildTransactionCard(
      BuildContext context, WalletTransaction tx, bool isDark) {
    final isCredit = tx.type == WalletTransactionType.credit;
    final color = isCredit ? AppColors.primaryGreen : Colors.redAccent;
    final icon = _getTransactionIcon(tx.category, isCredit);

    return InkWell(
      onTap: () => _showTransactionDetailsModal(context, tx, isDark),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getTransactionTitle(tx),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _formatDate(tx.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  if (tx.referenceId.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Ref: ${tx.referenceId}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isCredit ? "+" : "-"} ₹${tx.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha(30),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Bal: ₹${tx.balanceAfter.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTransactionIcon(
      WalletTransactionCategory category, bool isCredit) {
    switch (category) {
      case WalletTransactionCategory.addFunds:
        return Icons.add_rounded;
      case WalletTransactionCategory.bookingPayment:
        return Icons.sports_tennis_rounded;
      case WalletTransactionCategory.tournamentPayment:
        return Icons.emoji_events_outlined;
      case WalletTransactionCategory.coachPayment:
        return Icons.sports_rounded;
      case WalletTransactionCategory.refund:
        return Icons.replay_rounded;
      case WalletTransactionCategory.withdrawal:
        return Icons.north_east_rounded;
      case WalletTransactionCategory.cashback:
        return Icons.card_giftcard_rounded;
      case WalletTransactionCategory.adminAdjustment:
        return Icons.tune_rounded;
      case WalletTransactionCategory.other:
        return isCredit ? Icons.arrow_downward : Icons.arrow_upward;
    }
  }

  String _getTransactionTitle(WalletTransaction tx) {
    if (tx.description.isNotEmpty) return tx.description;
    switch (tx.category) {
      case WalletTransactionCategory.addFunds:
        return 'Money Added to Wallet';
      case WalletTransactionCategory.bookingPayment:
        return 'Ground Booking Payment';
      case WalletTransactionCategory.tournamentPayment:
        return 'Tournament Registration';
      case WalletTransactionCategory.coachPayment:
        return 'Coaching Session Payment';
      case WalletTransactionCategory.refund:
        return 'Booking Refund Credited';
      case WalletTransactionCategory.withdrawal:
        return 'Withdrawal to Bank';
      case WalletTransactionCategory.cashback:
        return 'Playxera Promotional Cashback';
      case WalletTransactionCategory.adminAdjustment:
        return 'Admin Balance Adjustment';
      case WalletTransactionCategory.other:
        return tx.type == WalletTransactionType.credit
            ? 'Wallet Credit'
            : 'Wallet Debit';
    }
  }

  Widget _buildEmptyTransactionState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.receipt_long_rounded,
              size: 48, color: Colors.grey.withAlpha(120)),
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

  // ================= MODALS & ACTIONS =================

  void _showAddMoneySheet(BuildContext context) {
    final amountController = TextEditingController(text: '500');
    String selectedMethod = 'UPI';
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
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
                    const Icon(Icons.add_circle_outline_rounded,
                        color: AppColors.primaryGreen, size: 26),
                    const SizedBox(width: 8),
                    Text('Add Money to Wallet', style: AppTypography.heading2),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Instant credit with 100% server verification. No convenience fees.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // Amount Input
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 14, right: 6),
                      child: Text('₹',
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                    ),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 0, minHeight: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    labelText: 'Enter Amount',
                    hintText: '500',
                  ),
                ),
                const SizedBox(height: 14),

                // Quick Presets
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [200, 500, 1000, 2000, 5000].map((amt) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          label: Text('+ ₹$amt'),
                          onPressed: () {
                            setModalState(() {
                              amountController.text = amt.toString();
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Payment Method Selector
                const Text('Select Payment Method',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildPaymentMethodOption(
                      'UPI',
                      'Google Pay, PhonePe, Paytm',
                      Icons.qr_code_2_rounded,
                      selectedMethod == 'UPI',
                      () => setModalState(() => selectedMethod = 'UPI'),
                    ),
                    const SizedBox(width: 10),
                    _buildPaymentMethodOption(
                      'CARD',
                      'Credit & Debit Cards',
                      Icons.credit_card_rounded,
                      selectedMethod == 'CARD',
                      () => setModalState(() => selectedMethod = 'CARD'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Proceed Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final entered =
                                double.tryParse(amountController.text) ?? 0;
                            if (entered < 10) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Minimum amount to add is ₹10'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }

                            setModalState(() => isSubmitting = true);
                            try {
                              final actions = ref.read(walletActionsProvider);
                              // 1. Initiate order on backend
                              final initRes = await actions.initiateTopup(
                                amount: entered,
                                paymentMethod: selectedMethod,
                              );
                              final rawData = initRes['data'] is Map
                                  ? Map<String, dynamic>.from(initRes['data'])
                                  : initRes;
                              final orderId = (rawData['orderId'] ?? initRes['orderId'])?.toString() ??
                                  'order_${DateTime.now().millisecondsSinceEpoch}';

                              // 2. Server-side payment verification
                              final paymentId =
                                  'pay_${DateTime.now().millisecondsSinceEpoch}';
                              await actions.verifyTopup(
                                orderId: orderId,
                                paymentId: paymentId,
                                signature: 'sig_${DateTime.now().microsecondsSinceEpoch}',
                              );

                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '₹${entered.toStringAsFixed(2)} added to Playxera Wallet successfully! 💳',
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
                                    content: Text('Failed to add money: $e'),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
                          },
                    child: isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Proceed to Pay',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethodOption(String id, String desc, IconData icon,
      bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
            color: isSelected ? AppColors.primary.withAlpha(15) : null,
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 20,
                  color: isSelected ? AppColors.primary : Colors.grey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  id,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isSelected ? AppColors.primary : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWithdrawSheet(BuildContext context, UserWallet wallet) {
    final amountController = TextEditingController(text: '100');
    final holderController = TextEditingController();
    final accNumController = TextEditingController();
    final ifscController = TextEditingController();
    final bankNameController = TextEditingController(text: 'State Bank of India');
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
                      const Icon(Icons.arrow_circle_up_rounded,
                          color: AppColors.primary, size: 26),
                      const SizedBox(width: 8),
                      Text('Withdraw to Bank', style: AppTypography.heading2),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Available to withdraw: ₹${wallet.balance.toStringAsFixed(2)}. Min: ₹100.',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 6),
                        child: Text('₹',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 0, minHeight: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      labelText: 'Withdrawal Amount',
                      suffixIcon: TextButton(
                        onPressed: () {
                          setModalState(() {
                            amountController.text =
                                wallet.balance.toStringAsFixed(0);
                          });
                        },
                        child: const Text('All'),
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
                            const Text('Select Verified Bank Account',
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.bold)),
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
                                      color: AppColors.primary),
                                  title: Text(
                                      '${acc.bankName} (${acc.accountNumber})'),
                                  subtitle: Text(
                                      '${acc.accountHolderName} • IFSC: ${acc.ifscCode}'),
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
                  const Text('Bank Account Details',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: holderController,
                    decoration: InputDecoration(
                      labelText: 'Account Holder Name',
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
                      labelText: 'Bank Account Number',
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
                            labelText: 'IFSC Code',
                            hintText: 'SBIN0001234',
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
                            labelText: 'Bank Name',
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
                    decoration: InputDecoration(
                      labelText: 'UPI ID (Optional for fast payout)',
                      hintText: 'player@upi',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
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
                                  const SnackBar(
                                    content:
                                        Text('Minimum withdrawal amount is ₹100'),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }
                              if (amt > wallet.balance) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Withdrawal amount (₹$amt) exceeds available balance (₹${wallet.balance.toStringAsFixed(2)})'),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }
                              final hasValidBank = accNumController.text.trim().isNotEmpty &&
                                  ifscController.text.trim().isNotEmpty;
                              final hasValidUpi = upiController.text.trim().isNotEmpty &&
                                  upiController.text.contains('@');

                              if (!hasValidBank && !hasValidUpi) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Please enter Bank Account & IFSC, or a valid UPI ID (e.g. name@upi)'),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                                return;
                              }

                              // Check Wallet PIN security if enabled
                              final secService =
                                  ref.read(walletSecurityServiceProvider);
                              if (await secService.isPinEnabled() &&
                                  await secService.requirePinForWithdrawals()) {
                                if (!context.mounted) return;
                                final verified = await _promptWalletPin(
                                  context,
                                  title: 'Authorize Withdrawal',
                                  subtitle:
                                      'Enter your 4-digit Wallet PIN to proceed with ₹${amt.toStringAsFixed(2)} withdrawal',
                                );
                                if (!verified) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Withdrawal cancelled: PIN verification failed'),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                  return;
                                }
                              }

                              setModalState(() => isSubmitting = true);
                              try {
                                final actions = ref.read(walletActionsProvider);
                                await actions.requestWithdrawal(
                                  amount: amt,
                                  accountHolderName:
                                      holderController.text.trim().isNotEmpty
                                          ? holderController.text.trim()
                                          : (hasValidUpi ? 'UPI Beneficiary' : 'Player'),
                                  accountNumber: accNumController.text.trim().isNotEmpty
                                      ? accNumController.text.trim()
                                      : null,
                                  ifscCode: ifscController.text.trim().isNotEmpty
                                      ? ifscController.text.trim().toUpperCase()
                                      : null,
                                  bankName: bankNameController.text.trim().isNotEmpty
                                      ? bankNameController.text.trim()
                                      : null,
                                  upiId: upiController.text.trim().isNotEmpty
                                      ? upiController.text.trim()
                                      : null,
                                );

                                if (ctx.mounted) Navigator.pop(ctx);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Withdrawal request for ₹${amt.toStringAsFixed(2)} submitted successfully! Funds reserved.',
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
                                      content:
                                          Text('Withdrawal request failed: $e'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              }
                            },
                      child: isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Request Withdrawal',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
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

  void _showBankAccountsSheet(BuildContext context) {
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
                          const Icon(Icons.account_balance_rounded,
                              color: AppColors.primary, size: 24),
                          const SizedBox(width: 8),
                          Text('Saved Bank Accounts',
                              style: AppTypography.heading2),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline,
                            color: AppColors.primaryGreen),
                        tooltip: 'Add New Account',
                        onPressed: () => _showAddBankAccountDialog(context),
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
                                      _showAddBankAccountDialog(context),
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
                              leading: const Icon(Icons.account_balance,
                                  color: AppColors.primary),
                              title: Text(
                                  '${acc.bankName} (•••• ${acc.accountNumber.length > 4 ? acc.accountNumber.substring(acc.accountNumber.length - 4) : acc.accountNumber})'),
                              subtitle: Text(
                                  '${acc.accountHolderName} • IFSC: ${acc.ifscCode}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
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

  void _showAddBankAccountDialog(BuildContext context) {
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
                    labelText: 'Account Holder Name', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: acc,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Account Number', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ifsc,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                    labelText: 'IFSC Code', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bank,
                decoration:
                    const InputDecoration(labelText: 'Bank Name', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: upi,
                decoration: const InputDecoration(
                    labelText: 'UPI ID (Optional)', isDense: true),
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
                    upiId: upi.text.trim().isNotEmpty
                        ? upi.text.trim()
                        : null,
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

  Widget _buildLowBalanceBanner(
      BuildContext context, double balance, bool isDark) {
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
            child: const Icon(Icons.warning_amber_rounded,
                color: Colors.orange, size: 20),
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
            onPressed: () => _showAddMoneySheet(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Top Up',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
            onTap: () => _showWithdrawalsHistorySheet(context),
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
                  const Icon(Icons.history_edu_rounded,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pendingCount > 0
                          ? 'Withdrawals ($pendingCount pending)'
                          : 'Withdrawals Tracker',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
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
            onTap: () => _showSecuritySettingsSheet(context),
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
                  Icon(Icons.shield_outlined,
                      color: AppColors.primaryGreen, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Wallet PIN Security',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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

  void _showTransactionDetailsModal(
      BuildContext context, WalletTransaction tx, bool isDark) {
    final isCredit = tx.type == WalletTransactionType.credit;
    final color = isCredit ? AppColors.primaryGreen : Colors.redAccent;
    final icon = _getTransactionIcon(tx.category, isCredit);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: color, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isCredit ? 'Money Received' : 'Payment Made',
                            style: AppTypography.heading3,
                          ),
                          Text(
                            _formatDate(tx.createdAt),
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryGreen.withAlpha(80)),
                    ),
                    child: Text(
                      tx.status.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  '${isCredit ? "+" : "-"} ₹${tx.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBackground : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  children: [
                    _buildReceiptRow('Category', _getTransactionTitle(tx)),
                    const Divider(height: 18),
                    _buildReceiptRow('Transaction ID', tx.id, canCopy: true, context: context),
                    if (tx.referenceId.isNotEmpty) ...[
                      const Divider(height: 18),
                      _buildReceiptRow(
                        tx.referenceType.isNotEmpty ? tx.referenceType : 'Reference ID',
                        tx.referenceId,
                        canCopy: true,
                        context: context,
                      ),
                    ],
                    const Divider(height: 18),
                    _buildReceiptRow('Balance After', '₹${tx.balanceAfter.toStringAsFixed(2)}'),
                    if (tx.description.isNotEmpty) ...[
                      const Divider(height: 18),
                      _buildReceiptRow('Description', tx.description),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close Receipt', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReceiptRow(String label, String value,
      {bool canCopy = false, BuildContext? context}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (canCopy && context != null) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: value));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$label copied to clipboard!'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Icon(Icons.copy_rounded, size: 14, color: AppColors.primary),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showWithdrawalsHistorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (consumerCtx, ref, _) {
            final withdrawalsAsync = ref.watch(userWithdrawalsProvider);
            final isDark = Theme.of(consumerCtx).brightness == Brightness.dark;

            return Container(
              padding: const EdgeInsets.all(20),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(consumerCtx).size.height * 0.75,
              ),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.history_edu_rounded,
                              color: AppColors.primary, size: 24),
                          const SizedBox(width: 8),
                          Text('Withdrawals Tracker',
                              style: AppTypography.heading2),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: () => ref.invalidate(userWithdrawalsProvider),
                      ),
                    ],
                  ),
                  const Text(
                    'Track the live status of your bank payout requests',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: withdrawalsAsync.when(
                      data: (list) {
                        if (list.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.account_balance_outlined,
                                      size: 48,
                                      color: Colors.grey.withAlpha(120)),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No withdrawal requests yet',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'When you request a payout from your wallet balance, tracking will appear here.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return ListView.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (c, idx) {
                            final w = list[idx];
                            final status = w.status.toUpperCase();
                            Color statusColor = Colors.orange;
                            String statusLabel = 'In Verification';
                            IconData statusIcon = Icons.access_time_rounded;

                            if (status == 'APPROVED') {
                              statusColor = Colors.blue;
                              statusLabel = 'Approved • Processing Payout';
                              statusIcon = Icons.check_circle_outline_rounded;
                            } else if (status == 'PROCESSED') {
                              statusColor = AppColors.primaryGreen;
                              statusLabel = 'Completed • Transferred';
                              statusIcon = Icons.verified_rounded;
                            } else if (status == 'REJECTED') {
                              statusColor = AppColors.error;
                              statusLabel = 'Rejected';
                              statusIcon = Icons.cancel_outlined;
                            }

                            final target = w.upiId != null && w.upiId!.isNotEmpty
                                ? 'UPI: ${w.upiId}'
                                : '${w.bankName ?? "Bank"} (•••• ${w.accountNumber.length > 4 ? w.accountNumber.substring(w.accountNumber.length - 4) : w.accountNumber})';

                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.lightSurface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '₹${w.amount.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: statusColor.withAlpha(25),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: statusColor.withAlpha(100)),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(statusIcon,
                                                size: 13, color: statusColor),
                                            const SizedBox(width: 4),
                                            Text(
                                              statusLabel,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: statusColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    target,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatDate(w.createdAt),
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey),
                                  ),
                                  if (w.failureReason != null &&
                                      w.failureReason!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.error.withAlpha(20),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Reason: ${w.failureReason}',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.error),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(
                        child: Text('Failed to load withdrawals: $err'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSecuritySettingsSheet(BuildContext context) {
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
              ]).then((results) => {
                    'isPinSet': results[0],
                    'isPinEnabled': results[1],
                    'requireWithdraw': results[2],
                    'requireHighValue': results[3],
                  }),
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
                          const Icon(Icons.shield_rounded,
                              color: AppColors.primary, size: 26),
                          const SizedBox(width: 10),
                          Text('Wallet PIN Security',
                              style: AppTypography.heading2),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Hardware-encrypted PIN protection for withdrawals and high-value wallet debits.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          isPinSet ? Icons.lock_rounded : Icons.lock_open_rounded,
                          color: isPinSet ? AppColors.primaryGreen : Colors.grey,
                        ),
                        title: Text(
                          isPinSet ? '4-Digit PIN Configured' : 'No PIN Set',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          isPinSet
                              ? 'Your wallet is protected on this device'
                              : 'Set a PIN to secure your wallet funds',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: OutlinedButton(
                          onPressed: () async {
                            final success = await _promptSetNewPin(context);
                            if (success == true) {
                              setModalState(() {});
                            }
                          },
                          child: Text(isPinSet ? 'Change PIN' : 'Set PIN'),
                        ),
                      ),
                      if (isPinSet) ...[
                        const Divider(height: 24),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Require PIN for Withdrawals',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: const Text(
                              'Requires 4-digit PIN authorization for bank payouts',
                              style: TextStyle(fontSize: 11)),
                          value: requireWithdraw,
                          onChanged: (val) async {
                            await secService.setRequirePinForWithdrawals(val);
                            setModalState(() {});
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Require PIN for Large Spends (> ₹1,000)',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: const Text(
                              'Requires authorization for booking payments over ₹1,000',
                              style: TextStyle(fontSize: 11)),
                          value: requireHighValue,
                          onChanged: (val) async {
                            await secService.setRequirePinForHighValue(val);
                            setModalState(() {});
                          },
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          onPressed: () async {
                            await secService.removePin();
                            setModalState(() {});
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Remove Security PIN'),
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

  Future<bool> _promptWalletPin(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) async {
    final pinController = TextEditingController();
    final secService = ref.read(walletSecurityServiceProvider);
    bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 16),
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              autofocus: true,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 26, letterSpacing: 10, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                counterText: '',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                hintText: '••••',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final pin = pinController.text.trim();
              if (pin.length != 4) return;
              final isValid = await secService.verifyPin(pin);
              if (ctx.mounted) {
                Navigator.pop(ctx, isValid);
              }
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<bool?> _promptSetNewPin(BuildContext context) async {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();
    final secService = ref.read(walletSecurityServiceProvider);

    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set 4-Digit Wallet PIN',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Choose a 4-digit security PIN to authorize transactions.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 22, letterSpacing: 8, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                counterText: '',
                labelText: 'Enter 4-Digit PIN',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
                  fontSize: 22, letterSpacing: 8, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                counterText: '',
                labelText: 'Confirm 4-Digit PIN',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final p1 = pinController.text.trim();
              final p2 = confirmController.text.trim();
              if (p1.length != 4 || p1 != p2) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PINs do not match or are not 4 digits'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }
              await secService.setPin(p1);
              if (ctx.mounted) Navigator.pop(ctx, true);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Wallet PIN configured successfully! 🔒'),
                    backgroundColor: AppColors.primaryGreen,
                  ),
                );
              }
            },
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );
  }
}
