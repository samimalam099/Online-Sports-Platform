import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/payment_local_data_source.dart';
import '../../data/repositories/mock_payment_provider.dart';
import '../../domain/entities/coupon.dart';
import '../../domain/entities/financial_transaction.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/partner_earning.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/user_wallet.dart';
import '../../domain/services/payment_provider.dart';

import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../../core/providers/core_providers.dart';

final paymentDataSourceProvider = Provider<PaymentLocalDataSource>((ref) {
  return PaymentLocalDataSource();
});

final paymentGatewayProvider = Provider<PaymentProvider>((ref) {
  return MockPaymentProvider();
});

final activeUserIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id ?? '';
});
final activePartnerIdProvider = StateProvider<String>((ref) => 'coach_1');

final paymentHistoryProvider =
    FutureProvider<List<FinancialTransaction>>((ref) async {
  final dataSource = ref.watch(paymentDataSourceProvider);
  final userId = ref.watch(activeUserIdProvider);
  return dataSource.getTransactions(userId);
});

final userInvoicesProvider = FutureProvider<List<Invoice>>((ref) async {
  final dataSource = ref.watch(paymentDataSourceProvider);
  final userId = ref.watch(activeUserIdProvider);
  return dataSource.getInvoices(userId);
});

final userWalletProvider = FutureProvider<UserWallet>((ref) async {
  final dataSource = ref.watch(paymentDataSourceProvider);
  final userId = ref.watch(activeUserIdProvider);
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/wallet');
    final data = res is Map && res.containsKey('data') ? res['data'] : res;
    if (data is Map) {
      return UserWallet.fromJson(Map<String, dynamic>.from(data), userId);
    }
  } catch (_) {
    // Fallback to local data source if backend fails or offline
  }
  return dataSource.getWallet(userId);
});

class WalletActions {
  final Ref ref;
  WalletActions(this.ref);

  Future<Map<String, dynamic>> initiateTopup({
    required double amount,
    String paymentMethod = 'UPI',
  }) async {
    final apiClient = ref.read(apiClientProvider);
    final res = await apiClient.post(
      '/wallet/topup/initiate',
      data: {
        'amount': amount,
        'paymentMethod': paymentMethod,
      },
    );
    return res is Map && res.containsKey('data')
        ? Map<String, dynamic>.from(res['data'])
        : Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> verifyTopup({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final apiClient = ref.read(apiClientProvider);
    final res = await apiClient.post(
      '/wallet/topup/verify',
      data: {
        'orderId': orderId,
        'paymentId': paymentId,
        'signature': signature,
      },
    );
    ref.invalidate(userWalletProvider);
    return res is Map && res.containsKey('data')
        ? Map<String, dynamic>.from(res['data'])
        : Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> payFromWallet({
    required double amount,
    required String referenceId,
    required String referenceType,
    String? description,
  }) async {
    final apiClient = ref.read(apiClientProvider);
    final res = await apiClient.post(
      '/wallet/pay',
      data: {
        'amount': amount,
        'referenceId': referenceId,
        'referenceType': referenceType,
        'description': description,
      },
    );
    ref.invalidate(userWalletProvider);
    return res is Map && res.containsKey('data')
        ? Map<String, dynamic>.from(res['data'])
        : Map<String, dynamic>.from(res as Map);
  }

  Future<Map<String, dynamic>> requestWithdrawal({
    required double amount,
    String? bankAccountId,
    String? accountHolderName,
    String? accountNumber,
    String? ifscCode,
    String? bankName,
    String? upiId,
  }) async {
    final apiClient = ref.read(apiClientProvider);
    final res = await apiClient.post(
      '/wallet/withdraw',
      data: {
        'amount': amount,
        if (bankAccountId != null) 'bankAccountId': bankAccountId,
        if (accountHolderName != null) 'accountHolderName': accountHolderName,
        if (accountNumber != null) 'accountNumber': accountNumber,
        if (ifscCode != null) 'ifscCode': ifscCode,
        if (bankName != null) 'bankName': bankName,
        if (upiId != null) 'upiId': upiId,
      },
    );
    ref.invalidate(userWalletProvider);
    return res is Map && res.containsKey('data')
        ? Map<String, dynamic>.from(res['data'])
        : Map<String, dynamic>.from(res as Map);
  }

  Future<UserBankAccount> addBankAccount({
    required String accountHolderName,
    required String accountNumber,
    required String ifscCode,
    required String bankName,
    String? upiId,
    bool isDefault = false,
  }) async {
    final apiClient = ref.read(apiClientProvider);
    final res = await apiClient.post(
      '/wallet/bank-accounts',
      data: {
        'accountHolderName': accountHolderName,
        'accountNumber': accountNumber,
        'ifscCode': ifscCode,
        'bankName': bankName,
        if (upiId != null) 'upiId': upiId,
        'isDefault': isDefault,
      },
    );
    ref.invalidate(userBankAccountsProvider);
    final data = res is Map && res.containsKey('data') ? res['data'] : res;
    return UserBankAccount.fromJson(Map<String, dynamic>.from(data as Map));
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

final userBankAccountsProvider =
    FutureProvider<List<UserBankAccount>>((ref) async {
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/wallet/bank-accounts');
    final data = res is Map && res.containsKey('data') ? res['data'] : res;
    if (data is List) {
      return data
          .map((e) =>
              UserBankAccount.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
  } catch (_) {}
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
