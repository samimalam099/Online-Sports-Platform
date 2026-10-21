import 'package:go_router/go_router.dart';
import '../app_routes.dart';
import '../../../features/payments/presentation/pages/checkout_page.dart'
    as central_checkout;
import '../../../features/payments/presentation/pages/invoice_detail_page.dart';
import '../../../features/payments/presentation/pages/partner_earnings_page.dart';
import '../../../features/payments/presentation/pages/payment_history_page.dart'
    as central_payments;
import '../../../features/payments/presentation/pages/subscription_plans_page.dart';
import '../../../features/payments/presentation/pages/wallet_page.dart';

final List<RouteBase> paymentRoutes = [
  GoRoute(
    path: AppRoutes.payments,
    builder: (context, state) => const central_payments.PaymentHistoryPage(),
  ),
  GoRoute(
    path: AppRoutes.checkout,
    builder: (context, state) {
      final purpose = state.uri.queryParameters['purpose'] ?? 'groundBooking';
      final refId = state.uri.queryParameters['referenceId'] ?? 'GRD-101';
      final baseAmt =
          double.tryParse(state.uri.queryParameters['baseAmount'] ?? '800.0') ??
              800.0;
      return central_checkout.CheckoutPage(
        purpose: purpose,
        referenceId: refId,
        baseAmount: baseAmt,
      );
    },
  ),
  GoRoute(
    path: AppRoutes.wallet,
    builder: (context, state) => const WalletPage(),
  ),
  GoRoute(
    path: AppRoutes.subscriptions,
    builder: (context, state) => const SubscriptionPlansPage(),
  ),
  GoRoute(
    path: AppRoutes.partnerEarnings,
    builder: (context, state) => const PartnerEarningsPage(),
  ),
  GoRoute(
    path: AppRoutes.invoiceDetail,
    builder: (context, state) => const InvoiceDetailPage(),
  ),
];
