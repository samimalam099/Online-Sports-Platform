import '../../domain/entities/coupon.dart';
import '../../domain/entities/financial_transaction.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/partner_earning.dart';
import '../../domain/entities/payment_intent.dart';
import '../../domain/entities/payment_webhook_event.dart';
import '../../domain/entities/refund_request.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/user_wallet.dart';

class PaymentLocalDataSource {
  final List<PaymentIntent> _intents = [];
  final List<FinancialTransaction> _transactions = [];
  final List<RefundRequest> _refunds = [];
  final List<Invoice> _invoices = [];
  final Map<String, UserWallet> _wallets = {};
  final List<WalletTransaction> _walletTxns = [];
  final List<PartnerEarning> _partnerEarnings = [];
  final Set<String> _processedWebhookEventIds = {};

  final List<Coupon> _coupons = [
    Coupon(
      id: 'c_1',
      code: 'SPORTS10',
      type: CouponType.percentage,
      value: 10.0,
      minimumAmount: 500.0,
      maximumDiscount: 200.0,
      validFrom: DateTime.now().subtract(const Duration(days: 30)),
      validUntil: DateTime.now().add(const Duration(days: 60)),
    ),
    Coupon(
      id: 'c_2',
      code: 'FLAT100',
      type: CouponType.fixed,
      value: 100.0,
      minimumAmount: 1000.0,
      maximumDiscount: 100.0,
      validFrom: DateTime.now().subtract(const Duration(days: 30)),
      validUntil: DateTime.now().add(const Duration(days: 60)),
    ),
  ];

  final List<SubscriptionPlan> _subscriptionPlans = const [
    SubscriptionPlan(
      id: 'plan_pro',
      name: 'Pro Player Membership',
      description:
          'Access advanced AI video analysis, priority ground bookings & partner discounts.',
      price: 499.0,
      currency: 'INR',
      billingPeriod: BillingPeriod.monthly,
      features: [
        'advanced_video_analysis',
        'priority_booking',
        'marketplace_discount'
      ],
    ),
    SubscriptionPlan(
      id: 'plan_academy_pro',
      name: 'Academy Pro SaaS Tier',
      description:
          'Unlimited batch management, coach performance reports & payment automation.',
      price: 2999.0,
      currency: 'INR',
      billingPeriod: BillingPeriod.monthly,
      features: [
        'academy_analytics',
        'attendance_automation',
        'custom_branding'
      ],
    ),
  ];

  PaymentLocalDataSource() {
    _seedInitialData();
  }

  void _seedInitialData() {
    _wallets['usr_101'] = const UserWallet(
      id: 'w_101',
      userId: 'usr_101',
      balance: 1500.0,
      currency: 'INR',
      status: 'active',
    );

    _transactions.add(
      FinancialTransaction(
        id: 'txn_101',
        userId: 'usr_101',
        paymentIntentId: 'pi_101',
        referenceType: 'groundBooking',
        referenceId: 'GRD-101',
        amountPaise: 80000,
        currency: 'INR',
        status: PaymentStatus.success,
        providerTransactionId: 'pay_mock_101',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    );

    _invoices.add(
      Invoice(
        id: 'inv_101',
        invoiceNumber: 'INV-2026-101',
        userId: 'usr_101',
        referenceType: 'groundBooking',
        referenceId: 'GRD-101',
        amount: 800.0,
        tax: 144.0,
        currency: 'INR',
        status: 'paid',
        issuedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    );

    _partnerEarnings.add(
      PartnerEarning(
        id: 'pe_101',
        partnerId: 'coach_1',
        referenceType: 'coachBooking',
        referenceId: 'COACH-101',
        grossAmount: 1500.0,
        platformFee: 30.0,
        netAmount: 1470.0,
        status: EarningStatus.available,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );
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
