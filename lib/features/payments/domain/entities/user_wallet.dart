enum WalletTransactionType {
  credit,
  debit,
  refund,
  adjustment,
}

class WalletTransaction {
  final String id;
  final String walletId;
  final WalletTransactionType type;
  final double amount;
  final String referenceId;
  final String status;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.walletId,
    required this.type,
    required this.amount,
    required this.referenceId,
    this.status = 'success',
    required this.createdAt,
  });
}

class UserWallet {
  final String id;
  final String userId;
  final double balance;
  final String currency;
  final String status; // active, frozen

  const UserWallet({
    required this.id,
    required this.userId,
    required this.balance,
    this.currency = 'INR',
    this.status = 'active',
  });
}
