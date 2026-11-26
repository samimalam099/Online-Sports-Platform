import 'package:flutter/material.dart';
import '../../domain/entities/user_wallet.dart';

const List<String> _kWalletMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatWalletDate(DateTime dt) {
  final day = dt.day.toString().padLeft(2, '0');
  final month = _kWalletMonths[dt.month - 1];
  final year = dt.year;
  final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final amPm = dt.hour >= 12 ? 'PM' : 'AM';
  return '$day $month $year, $hour:$minute $amPm';
}

IconData getWalletTransactionIcon(
  WalletTransactionCategory category,
  bool isCredit,
) {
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
    case WalletTransactionCategory.transfer:
      return isCredit ? Icons.call_received_rounded : Icons.call_made_rounded;
    case WalletTransactionCategory.other:
      return isCredit ? Icons.arrow_downward : Icons.arrow_upward;
  }
}

String getWalletTransactionTitle(WalletTransaction tx) {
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
    case WalletTransactionCategory.transfer:
      return tx.type == WalletTransactionType.credit
          ? 'Transfer Received'
          : 'Transfer Sent';
    case WalletTransactionCategory.other:
      return tx.type == WalletTransactionType.credit
          ? 'Wallet Credit'
          : 'Wallet Debit';
  }
}
