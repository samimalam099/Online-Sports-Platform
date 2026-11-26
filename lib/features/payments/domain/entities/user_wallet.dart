enum WalletTransactionType {
  credit,
  debit,
  refund,
  adjustment,
}

enum WalletTransactionCategory {
  addFunds,
  bookingPayment,
  tournamentPayment,
  coachPayment,
  refund,
  withdrawal,
  cashback,
  adminAdjustment,
  transfer,
  other,
}

class WalletTransaction {
  final String id;
  final String walletId;
  final WalletTransactionType type;
  final WalletTransactionCategory category;
  final double amount;
  final int amountPaise;
  final double balanceAfter;
  final String referenceId;
  final String referenceType;
  final String description;
  final String status;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.walletId,
    required this.type,
    this.category = WalletTransactionCategory.other,
    required this.amount,
    this.amountPaise = 0,
    this.balanceAfter = 0.0,
    this.referenceId = '',
    this.referenceType = '',
    this.description = '',
    this.status = 'SUCCESS',
    required this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    final typeStr = (json['type'] ?? 'CREDIT').toString().toUpperCase();
    final type = typeStr == 'DEBIT'
        ? WalletTransactionType.debit
        : WalletTransactionType.credit;

    final catStr = (json['category'] ?? '').toString().toUpperCase();
    WalletTransactionCategory cat = WalletTransactionCategory.other;
    if (catStr == 'ADD_FUNDS') {
      cat = WalletTransactionCategory.addFunds;
    } else if (catStr == 'BOOKING_PAYMENT') {
      cat = WalletTransactionCategory.bookingPayment;
    } else if (catStr == 'TOURNAMENT_PAYMENT') {
      cat = WalletTransactionCategory.tournamentPayment;
    } else if (catStr == 'COACH_PAYMENT') {
      cat = WalletTransactionCategory.coachPayment;
    } else if (catStr == 'REFUND') {
      cat = WalletTransactionCategory.refund;
    } else if (catStr == 'WITHDRAWAL') {
      cat = WalletTransactionCategory.withdrawal;
    } else if (catStr == 'CASHBACK') {
      cat = WalletTransactionCategory.cashback;
    } else if (catStr == 'ADMIN_ADJUSTMENT') {
      cat = WalletTransactionCategory.adminAdjustment;
    } else if (catStr == 'TRANSFER' ||
        catStr.contains('TRANSFER') ||
        (json['referenceType'] ?? '').toString().toUpperCase() == 'PEER_TRANSFER') {
      cat = WalletTransactionCategory.transfer;
    }

    return WalletTransaction(
      id: (json['id'] ?? '').toString(),
      walletId: (json['walletId'] ?? '').toString(),
      type: type,
      category: cat,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      amountPaise: (json['amountPaise'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balanceAfter'] as num?)?.toDouble() ?? 0.0,
      referenceId: (json['referenceId'] ?? '').toString(),
      referenceType: (json['referenceType'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      status: (json['status'] ?? 'SUCCESS').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class WithdrawalItem {
  final String id;
  final double amount;
  final double fee;
  final double netAmount;
  final String status;
  final String accountHolderName;
  final String accountNumber;
  final String ifscCode;
  final String? bankName;
  final String? upiId;
  final String? payoutReference;
  final String? failureReason;
  final String? adminNotes;
  final DateTime createdAt;

  const WithdrawalItem({
    required this.id,
    required this.amount,
    this.fee = 0.0,
    required this.netAmount,
    required this.status,
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
    this.bankName,
    this.upiId,
    this.payoutReference,
    this.failureReason,
    this.adminNotes,
    required this.createdAt,
  });

  factory WithdrawalItem.fromJson(Map<String, dynamic> json) {
    return WithdrawalItem(
      id: (json['id'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      netAmount: (json['netAmount'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] ?? 'PENDING').toString(),
      accountHolderName: (json['accountHolderName'] ?? '').toString(),
      accountNumber: (json['accountNumber'] ?? '').toString(),
      ifscCode: (json['ifscCode'] ?? '').toString(),
      bankName: json['bankName']?.toString(),
      upiId: json['upiId']?.toString(),
      payoutReference: json['payoutReference']?.toString(),
      failureReason: json['failureReason']?.toString(),
      adminNotes: json['adminNotes']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class UserBankAccount {
  final String id;
  final String accountHolderName;
  final String accountNumber;
  final String ifscCode;
  final String bankName;
  final String? upiId;
  final bool isDefault;
  final bool isVerified;

  const UserBankAccount({
    required this.id,
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
    required this.bankName,
    this.upiId,
    this.isDefault = false,
    this.isVerified = false,
  });

  factory UserBankAccount.fromJson(Map<String, dynamic> json) {
    return UserBankAccount(
      id: (json['id'] ?? '').toString(),
      accountHolderName: (json['accountHolderName'] ?? '').toString(),
      accountNumber: (json['accountNumber'] ?? '').toString(),
      ifscCode: (json['ifscCode'] ?? '').toString(),
      bankName: (json['bankName'] ?? '').toString(),
      upiId: json['upiId']?.toString(),
      isDefault: json['isDefault'] == true,
      isVerified: json['isVerified'] == true,
    );
  }
}

class UserWallet {
  final String id;
  final String userId;
  final double balance;
  final double lockedAmount;
  final String currency;
  final String status;
  final double totalAdded;
  final double totalSpent;
  final double totalRefunded;
  final double totalWithdrawn;
  final double pendingWithdrawalAmount;
  final List<WalletTransaction> transactions;
  final List<WithdrawalItem> recentWithdrawals;

  const UserWallet({
    required this.id,
    required this.userId,
    required this.balance,
    this.lockedAmount = 0.0,
    this.currency = 'INR',
    this.status = 'active',
    this.totalAdded = 0.0,
    this.totalSpent = 0.0,
    this.totalRefunded = 0.0,
    this.totalWithdrawn = 0.0,
    this.pendingWithdrawalAmount = 0.0,
    this.transactions = const [],
    this.recentWithdrawals = const [],
  });

  double get balanceInRupees => balance;

  factory UserWallet.fromJson(
      Map<String, dynamic> json, String fallbackUserId) {
    final txList = (json['transactions'] as List<dynamic>?)
            ?.map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];
    final wdrList = (json['recentWithdrawals'] as List<dynamic>?)
            ?.map((e) => WithdrawalItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];

    return UserWallet(
      id: (json['id'] ?? 'wallet_$fallbackUserId').toString(),
      userId: (json['userId'] ?? fallbackUserId).toString(),
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      lockedAmount: (json['lockedAmount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? 'INR').toString(),
      status: (json['status'] ?? 'active').toString(),
      totalAdded: (json['totalAdded'] as num?)?.toDouble() ?? 0.0,
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0.0,
      totalRefunded: (json['totalRefunded'] as num?)?.toDouble() ?? 0.0,
      totalWithdrawn: (json['totalWithdrawn'] as num?)?.toDouble() ?? 0.0,
      pendingWithdrawalAmount:
          (json['pendingWithdrawalAmount'] as num?)?.toDouble() ?? 0.0,
      transactions: txList,
      recentWithdrawals: wdrList,
    );
  }
}
