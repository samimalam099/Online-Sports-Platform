enum BillingPeriod {
  monthly,
  quarterly,
  yearly,
}

enum SubscriptionStatus {
  trial,
  active,
  paused,
  cancelled,
  expired,
  paymentFailed,
}

class SubscriptionPlan {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final BillingPeriod billingPeriod;
  final List<String> features;
  final String status;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.currency = 'INR',
    required this.billingPeriod,
    required this.features,
    this.status = 'active',
  });
}

class Subscription {
  final String id;
  final String userId;
  final String planId;
  final SubscriptionStatus status;
  final String providerSubscriptionId;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime renewalDate;

  const Subscription({
    required this.id,
    required this.userId,
    required this.planId,
    required this.status,
    required this.providerSubscriptionId,
    required this.startDate,
    required this.endDate,
    required this.renewalDate,
  });

  bool get isActive =>
      status == SubscriptionStatus.active || status == SubscriptionStatus.trial;
}

class EntitlementService {
  final Subscription? activeSubscription;

  const EntitlementService({this.activeSubscription});

  bool hasFeature(String featureKey) {
    if (activeSubscription == null || !activeSubscription!.isActive) {
      return false;
    }
    // Entitlement features mapping
    return true;
  }
}
