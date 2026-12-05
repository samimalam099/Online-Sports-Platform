import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/payment_local_data_source.dart';
import '../../domain/entities/coupon.dart';
import '../../domain/entities/financial_transaction.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/partner_earning.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/user_wallet.dart';
import '../../domain/entities/payment_intent.dart';
import '../../domain/services/payment_provider.dart';

import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../organizer/presentation/providers/organizer_auth_providers.dart';
import '../../data/services/wallet_security_service.dart';
import '../../../../core/providers/core_providers.dart';

final paymentDataSourceProvider = Provider<PaymentLocalDataSource>((ref) {
  return PaymentLocalDataSource();
});

final paymentGatewayProvider = Provider<PaymentProvider>((ref) {
  throw UnsupportedError(
    'Direct mock PaymentProvider is disabled. Use Razorpay/Wallet backend endpoints.',
  );
});

final activeUserIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user != null && user.id.isNotEmpty) return user.id;
  try {
    final orgState = ref.watch(organizerAuthStateProvider);
    if (orgState.organizer?.id != null && orgState.organizer!.id.isNotEmpty) {
      return orgState.organizer!.id;
    }
  } catch (_) {}
  return '';
});
final activePartnerIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id ?? '';
});

final paymentHistoryProvider =
    FutureProvider.autoDispose<List<FinancialTransaction>>((ref) async {
  final userId = ref.watch(activeUserIdProvider);
  if (userId.isEmpty) return [];

  final apiClient = ref.watch(apiClientProvider);
  final res = await apiClient.get(
    '/wallet/transactions',
    queryParameters: {'userId': userId},
  );
  final data = _unwrapData(res);
  List items = [];
  if (data.containsKey('items') && data['items'] is List) {
    items = data['items'] as List;
  } else if (res is Map &&
      res['data'] is Map &&
      (res['data'] as Map)['items'] is List) {
    items = (res['data'] as Map)['items'] as List;
  }
  return items.map((item) {
    final m = Map<String, dynamic>.from(item as Map);
    final statusStr = (m['status'] ?? 'SUCCESS').toString().toUpperCase();
    PaymentStatus status;
    if (statusStr == 'SUCCESS') {
      status = PaymentStatus.success;
    } else if (statusStr == 'FAILED') {
      status = PaymentStatus.failed;
    } else {
      status = PaymentStatus.pending;
    }
    final paise = m['amountPaise'] as int? ??
        (((m['amount'] as num?)?.toDouble() ?? 0.0) * 100).toInt();
    return FinancialTransaction(
      id: (m['id'] ?? '').toString(),
      userId: (m['userId'] ?? userId).toString(),
      paymentIntentId: (m['referenceId'] ?? m['id'] ?? '').toString(),
      referenceType:
          (m['referenceType'] ?? m['category'] ?? 'WALLET').toString(),
      referenceId: (m['referenceId'] ?? m['id'] ?? '').toString(),
      amountPaise: paise,
      status: status,
      providerTransactionId: (m['walletId'] ?? '').toString(),
      createdAt:
          DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }).toList();
});

final walletTransactionsProvider = paymentHistoryProvider;

final userInvoicesProvider = FutureProvider.autoDispose<List<Invoice>>((ref) async {
  final userId = ref.watch(activeUserIdProvider);
  if (userId.isEmpty) return [];

  final apiClient = ref.watch(apiClientProvider);
  final res = await apiClient.get(
    '/wallet/transactions',
    queryParameters: {'userId': userId},
  );
  final data = _unwrapData(res);
  List items = [];
  if (data.containsKey('items') && data['items'] is List) {
    items = data['items'] as List;
  } else if (res is Map &&
      res['data'] is Map &&
      (res['data'] as Map)['items'] is List) {
    items = (res['data'] as Map)['items'] as List;
  }
  return items.map((item) {
    final m = Map<String, dynamic>.from(item as Map);
    final amt = (m['amount'] as num?)?.toDouble() ??
        ((m['amountPaise'] as num?)?.toDouble() ?? 0.0) / 100;
    return Invoice(
      id: 'INV-${m['id'] ?? ''}',
      invoiceNumber: 'PX-${(m['id'] ?? '').toString().toUpperCase()}',
      userId: (m['userId'] ?? userId).toString(),
      referenceType:
          (m['referenceType'] ?? m['category'] ?? 'WALLET').toString(),
      referenceId: (m['referenceId'] ?? m['id'] ?? '').toString(),
      amount: amt,
      tax: amt * 0.18,
      currency: 'INR',
      status: (m['status'] ?? 'paid').toString().toLowerCase(),
      issuedAt:
          DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }).toList();
});

Map<String, dynamic> _unwrapData(dynamic res) {
  if (res is! Map) return {};
  var map = Map<String, dynamic>.from(res);
  while (map.containsKey('data') && map['data'] is Map) {
    map = Map<String, dynamic>.from(map['data'] as Map);
  }
  return map;
}

dynamic _unwrapList(dynamic res) {
  if (res is List) return res;
  if (res is Map && res.containsKey('data')) {
    return _unwrapList(res['data']);
  }
  return [];
}

final userWalletProvider = FutureProvider.autoDispose<UserWallet>((ref) async {
  final userId = ref.watch(activeUserIdProvider);
  if (userId.isEmpty) {
    throw StateError('Please log in to view your wallet.');
  }
  final apiClient = ref.watch(apiClientProvider);
  final res = await apiClient.get(
    '/wallet',
    queryParameters: {'userId': userId},
  );
  final data = _unwrapData(res);
  if (data.isEmpty) {
    throw StateError('Failed to load wallet data.');
  }
  return UserWallet.fromJson(data, userId);
});

class WalletActions {
  final Ref ref;
  WalletActions(this.ref);

  Future<Map<String, dynamic>> initiateTopup({
    required double amount,
    String paymentMethod = 'UPI',
    String? pin,
    String? idempotencyKey,
  }) async {
    final userId = ref.read(activeUserIdProvider);
    if (userId.isEmpty) {
      throw StateError('Please log in to continue.');
    }
    final apiClient = ref.read(apiClientProvider);
    final secService = ref.read(walletSecurityServiceProvider);
    final effectivePin =
        (pin != null && pin.isNotEmpty) ? pin : secService.lastVerifiedPin;
    final res = await apiClient.post(
      '/wallet/topup/initiate',
      data: {
        'amount': amount,
        'paymentMethod': paymentMethod,
        if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
        if (effectivePin != null && effectivePin.isNotEmpty)
          'pin': effectivePin,
        'userId': userId,
      },
    );
    return _unwrapData(res);
  }

  Future<Map<String, dynamic>> verifyTopup({
    required String orderId,
    required String paymentId,
    required String signature,
    double? amount,
  }) async {
    final userId = ref.read(activeUserIdProvider);
    if (userId.isEmpty) {
      throw StateError('Please log in to continue.');
    }
    final apiClient = ref.read(apiClientProvider);
    final res = await apiClient.post(
      '/wallet/topup/verify',
      data: {
        'orderId': orderId,
        'paymentId': paymentId,
        'signature': signature,
        'userId': userId,
      },
    );
    ref.invalidate(userWalletProvider);
    ref.invalidate(walletTransactionsProvider);
    return _unwrapData(res);
  }

  Future<Map<String, dynamic>> payFromWallet({
    required double amount,
    required String referenceId,
    required String referenceType,
    String? description,
    String? pin,
    String? idempotencyKey,
  }) async {
    final userId = ref.read(activeUserIdProvider);
    if (userId.isEmpty) {
      throw StateError('Please log in to continue.');
    }
    final apiClient = ref.read(apiClientProvider);
    final secService = ref.read(walletSecurityServiceProvider);
    final effectivePin =
        (pin != null && pin.isNotEmpty) ? pin : secService.lastVerifiedPin;
    final effectiveIdempotencyKey =
        (idempotencyKey != null && idempotencyKey.trim().length >= 8)
            ? idempotencyKey.trim()
            : 'wlt_${referenceType}_${referenceId}_$userId';
    final res = await apiClient.post(
      '/wallet/pay',
      data: {
        'amount': amount,
        'referenceId': referenceId,
        'referenceType': referenceType,
        'description': description,
        if (effectivePin != null && effectivePin.isNotEmpty) 'pin': effectivePin,
        'idempotencyKey': effectiveIdempotencyKey,
      },
    );
    ref.invalidate(userWalletProvider);
    ref.invalidate(walletTransactionsProvider);
    return _unwrapData(res);
  }

  Future<Map<String, dynamic>> requestWithdrawal({
    required double amount,
    String? bankAccountId,
    String? accountHolderName,
    String? accountNumber,
    String? ifscCode,
    String? bankName,
    String? upiId,
    String? pin,
  }) async {
    final userId = ref.read(activeUserIdProvider);
    if (userId.isEmpty) {
      throw StateError('Please log in to continue.');
    }
    final apiClient = ref.read(apiClientProvider);
    final secService = ref.read(walletSecurityServiceProvider);
    final effectivePin =
        (pin != null && pin.isNotEmpty) ? pin : secService.lastVerifiedPin;
    final res = await apiClient.post(
      '/wallet/withdraw',
      data: {
        'amount': amount,
        if (effectivePin != null && effectivePin.isNotEmpty)
          'pin': effectivePin,
        'userId': userId,
        if (bankAccountId != null && bankAccountId.isNotEmpty)
          'bankAccountId': bankAccountId,
        if (accountHolderName != null && accountHolderName.isNotEmpty)
          'accountHolderName': accountHolderName,
        if (accountNumber != null && accountNumber.isNotEmpty)
          'accountNumber': accountNumber,
        if (ifscCode != null && ifscCode.isNotEmpty) 'ifscCode': ifscCode,
        if (bankName != null && bankName.isNotEmpty) 'bankName': bankName,
        if (upiId != null && upiId.isNotEmpty) 'upiId': upiId,
      },
    );
    ref.invalidate(userWalletProvider);
    ref.invalidate(walletTransactionsProvider);
    ref.invalidate(userWithdrawalsProvider);
    return _unwrapData(res);
  }

  Future<UserBankAccount> addBankAccount({
    String? accountHolderName,
    String? accountNumber,
    String? ifscCode,
    String? bankName,
    String? upiId,
    bool isDefault = false,
  }) async {
    final apiClient = ref.read(apiClientProvider);
    final res = await apiClient.post(
      '/wallet/bank-accounts',
      data: {
        if (accountHolderName != null && accountHolderName.isNotEmpty)
          'accountHolderName': accountHolderName,
        if (accountNumber != null && accountNumber.isNotEmpty)
          'accountNumber': accountNumber,
        if (ifscCode != null && ifscCode.isNotEmpty) 'ifscCode': ifscCode,
        if (bankName != null && bankName.isNotEmpty) 'bankName': bankName,
        if (upiId != null && upiId.isNotEmpty) 'upiId': upiId,
        'isDefault': isDefault,
      },
    );
    ref.invalidate(userBankAccountsProvider);
    final data = _unwrapData(res);
    return UserBankAccount.fromJson(data);
  }

  Future<void> deleteBankAccount(String accountId) async {
    final apiClient = ref.read(apiClientProvider);
    await apiClient.delete('/wallet/bank-accounts/$accountId');
    ref.invalidate(userBankAccountsProvider);
  }
}

final walletActionsProvider = Provider<WalletActions>((ref) {
  return WalletActions(ref);
});

final userWithdrawalsProvider =
    FutureProvider.autoDispose<List<WithdrawalItem>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final userId = ref.watch(activeUserIdProvider);
  if (userId.isEmpty) return [];
  final res = await apiClient.get('/wallet/withdrawals');
  final list = _unwrapList(res);
  if (list is List) {
    return list
        .map((e) =>
            WithdrawalItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
  return [];
});

final userBankAccountsProvider =
    FutureProvider.autoDispose<List<UserBankAccount>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final userId = ref.watch(activeUserIdProvider);
  if (userId.isEmpty) return [];
  final res = await apiClient.get('/wallet/bank-accounts');
  final list = _unwrapList(res);
  if (list is List) {
    return list
        .map((e) =>
            UserBankAccount.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
  return [];
});

final partnerEarningsProvider =
    FutureProvider<List<PartnerEarning>>((ref) async {
  final dataSource = ref.watch(paymentDataSourceProvider);
  final partnerId = ref.watch(activePartnerIdProvider);
  return dataSource.getPartnerEarnings(partnerId);
});

final subscriptionPlansProvider =
    FutureProvider<List<SubscriptionPlan>>((ref) async {
  final dataSource = ref.watch(paymentDataSourceProvider);
  return dataSource.getSubscriptionPlans();
});

final appliedCouponProvider = StateProvider<Coupon?>((ref) => null);
