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
  return dataSource.getWallet(userId);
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
