import '../../domain/entities/coupon.dart';
import '../../domain/entities/financial_transaction.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/partner_earning.dart';
import '../../domain/entities/payment_intent.dart';
import '../../domain/entities/payment_webhook_event.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/user_wallet.dart';

class PaymentLocalDataSource {
  final List<PaymentIntent> _intents = [];
  final List<FinancialTransaction> _transactions = [];
  final List<Invoice> _invoices = [];
  final Map<String, UserWallet> _wallets = {};
  final List<PartnerEarning> _partnerEarnings = [];
  final Set<String> _processedWebhookEventIds = {};

  final List<Coupon> _coupons = [];
  final List<SubscriptionPlan> _subscriptionPlans = [];

  PaymentLocalDataSource() {
    _seedInitialData();
  }

  void _seedInitialData() {
    // Clean production state: all transactions & wallets persisted in backend
  }

  Future<PaymentIntent> createPaymentIntent({
    required String userId,
    required PaymentPurpose purpose,
    required String referenceType,
    required String referenceId,
    required double amountRupees,
    String provider = 'mock',
  }) async {
    final intent = PaymentIntent(
      id: 'pi_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      purpose: purpose,
      referenceType: referenceType,
      referenceId: referenceId,
      amountPaise: (amountRupees * 100).round(),
      currency: 'INR',
      status: PaymentStatus.pending,
      provider: provider,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );
    _intents.add(intent);
    return intent;
  }

  Future<FinancialTransaction> verifyAndCompletePayment({
    required String paymentIntentId,
    required String providerTransactionId,
  }) async {
    final idx = _intents.indexWhere((i) => i.id == paymentIntentId);
    if (idx < 0) {
      throw Exception('PaymentIntent $paymentIntentId not found');
    }

    final intent = _intents[idx];
    final updatedIntent = PaymentIntent(
      id: intent.id,
      userId: intent.userId,
      purpose: intent.purpose,
      referenceType: intent.referenceType,
      referenceId: intent.referenceId,
      amountPaise: intent.amountPaise,
      currency: intent.currency,
      status: PaymentStatus.success,
      provider: intent.provider,
      createdAt: intent.createdAt,
      expiresAt: intent.expiresAt,
    );
    _intents[idx] = updatedIntent;

    final txn = FinancialTransaction(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      userId: intent.userId,
      paymentIntentId: intent.id,
      referenceType: intent.referenceType,
      referenceId: intent.referenceId,
      amountPaise: intent.amountPaise,
      currency: intent.currency,
      status: PaymentStatus.success,
      providerTransactionId: providerTransactionId,
      createdAt: DateTime.now(),
      completedAt: DateTime.now(),
    );
    _transactions.insert(0, txn);

    final invoice = Invoice(
      id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
      invoiceNumber:
          'INV-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      userId: intent.userId,
      referenceType: intent.referenceType,
      referenceId: intent.referenceId,
      amount: intent.amountPaise / 100.0,
      tax: ((intent.amountPaise / 100.0) * 0.18).roundToDouble(),
      currency: intent.currency,
      status: 'paid',
      issuedAt: DateTime.now(),
    );
    _invoices.insert(0, invoice);

    return txn;
  }

  Future<bool> processWebhookEvent(PaymentWebhookEvent event) async {
    // Webhook Idempotency Check
    if (_processedWebhookEventIds.contains(event.eventId)) {
      return false; // Ignored duplicate
    }
    _processedWebhookEventIds.add(event.eventId);
    return true;
  }

  Future<Coupon?> validateCoupon(String code, double subtotal) async {
    final idx =
        _coupons.indexWhere((c) => c.code.toUpperCase() == code.toUpperCase());
    if (idx >= 0) {
      final coupon = _coupons[idx];
      if (subtotal >= coupon.minimumAmount) return coupon;
    }
    return null;
  }

  Future<List<FinancialTransaction>> getTransactions(String userId) async {
    return _transactions.where((t) => t.userId == userId).toList();
  }

  Future<List<Invoice>> getInvoices(String userId) async {
    return _invoices.where((i) => i.userId == userId).toList();
  }

  Future<UserWallet> getWallet(String userId) async {
    return _wallets[userId] ??
        UserWallet(
            id: 'w_$userId', userId: userId, balance: 0.0, currency: 'INR');
  }

  Future<UserWallet> creditWallet(String userId, double amount) async {
    final current = await getWallet(userId);
    final updated = UserWallet(
      id: current.id,
      userId: userId,
      balance: current.balance + amount,
      currency: current.currency,
      status: current.status,
    );
    _wallets[userId] = updated;
    return updated;
  }

  Future<void> addTransaction(FinancialTransaction txn) async {
    _transactions.insert(0, txn);
  }

  Future<void> debitWallet(String userId, double amount) async {
    final current = await getWallet(userId);
    final newBalance =
        (current.balance - amount) > 0 ? (current.balance - amount) : 0.0;
    _wallets[userId] = UserWallet(
      id: current.id,
      userId: userId,
      balance: newBalance,
      currency: current.currency,
      status: current.status,
    );
  }

  Future<List<PartnerEarning>> getPartnerEarnings(String partnerId) async {
    return _partnerEarnings.where((e) => e.partnerId == partnerId).toList();
  }

  Future<List<SubscriptionPlan>> getSubscriptionPlans() async {
    return _subscriptionPlans;
  }
}
