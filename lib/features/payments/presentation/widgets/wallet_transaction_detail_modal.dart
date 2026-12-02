import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/user_wallet.dart';
import 'wallet_ui_helpers.dart';

import '../../../../core/localization/app_localizations.dart';
class WalletTransactionDetailModal {
  static void show(
    BuildContext context,
    WalletTransaction tx,
    bool isDark,
  ) {
    final isCredit = tx.type == WalletTransactionType.credit;
    final color = isCredit ? AppColors.primaryGreen : Colors.redAccent;
    final icon = getWalletTransactionIcon(tx.category, isCredit);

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
                            isCredit ? ctx.tr('Money Received') : ctx.tr('Payment Made'),
                            style: AppTypography.heading3,
                          ),
                          Text(
                            formatWalletDate(tx.createdAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryGreen.withAlpha(80),
                      ),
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
                  color: isDark
                      ? AppColors.darkBackground
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  children: [
                    _buildReceiptRow('Category', getWalletTransactionTitle(tx)),
                    const Divider(height: 18),
                    _buildReceiptRow(
                      'Transaction ID',
                      tx.id,
                      canCopy: true,
                      context: context,
                    ),
                    if (tx.referenceId.isNotEmpty) ...[
                      const Divider(height: 18),
                      _buildReceiptRow(
                        tx.referenceType.isNotEmpty
                            ? tx.referenceType
                            : 'Reference ID',
                        tx.referenceId,
                        canCopy: true,
                        context: context,
                      ),
                    ],
                    const Divider(height: 18),
                    _buildReceiptRow(
                      'Balance After',
                      '₹${tx.balanceAfter.toStringAsFixed(2)}',
                    ),
                    if (tx.description.isNotEmpty) ...[
                      const Divider(height: 18),
                      _buildReceiptRow('Description', tx.description),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: Text(ctx.tr('Copy Receipt')),
                      onPressed: () {
                        final receiptSummary = '''
Playxera Transaction Receipt
----------------------------
Type: ${isCredit ? 'CREDIT' : 'DEBIT'}
Category: ${getWalletTransactionTitle(tx)}
Amount: ₹${tx.amount.toStringAsFixed(2)}
Status: ${tx.status}
Txn ID: ${tx.id}
Date: ${formatWalletDate(tx.createdAt)}
${tx.referenceId.isNotEmpty ? 'Reference: ${tx.referenceId}\n' : ''}${tx.description.isNotEmpty ? 'Note: ${tx.description}\n' : ''}----------------------------
''';
                        Clipboard.setData(ClipboardData(text: receiptSummary));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Receipt summary copied to clipboard!')),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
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
                      child: Text(
                        ctx.tr('Close'),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildReceiptRow(
    String label,
    String value, {
    bool canCopy = false,
    BuildContext? context,
  }) {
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
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
