import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/payments/data/datasources/payment_local_data_source.dart';
import 'package:sports_platform/features/payments/domain/entities/subscription.dart';

void main() {
  group('Subscriptions & Entitlements Tests', () {
    late PaymentLocalDataSource dataSource;

    setUp(() {
      dataSource = PaymentLocalDataSource();
    });

    test('getSubscriptionPlans returns active subscription plans', () async {
      final plans = await dataSource.getSubscriptionPlans();

      expect(plans.length, equals(2));
      expect(plans.first.name, contains('Pro Player'));
      expect(plans.first.price, equals(499.0));
      expect(plans.first.features, contains('advanced_video_analysis'));
    });

    test('EntitlementService verifies active user features', () {
      final sub = Subscription(
        id: 'sub_1',
        userId: 'usr_101',
        planId: 'plan_pro',
        status: SubscriptionStatus.active,
        providerSubscriptionId: 'sub_prov_1',
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 20)),
        renewalDate: DateTime.now().add(const Duration(days: 20)),
      );

      final service = EntitlementService(activeSubscription: sub);
      expect(service.hasFeature('advanced_video_analysis'), isTrue);
    });
  });
}
