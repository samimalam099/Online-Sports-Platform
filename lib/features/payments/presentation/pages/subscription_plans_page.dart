import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class SubscriptionPlansPage extends ConsumerWidget {
  const SubscriptionPlansPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(subscriptionPlansProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Subscription Plans & Entitlements')),
      ),
      body: plansAsync.when(
        data: (plans) {
          return ListView.builder(
            padding: AppSpacing.insetAllLg,
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final plan = plans[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(plan.name, style: AppTypography.heading3),
                          Text(
                              '₹${plan.price.toStringAsFixed(0)}/${plan.billingPeriod.name}',
                              style: AppTypography.subtitle1.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      AppSpacing.gapXs,
                      Text(plan.description, style: AppTypography.body2),
                      AppSpacing.gapSm,
                      ...plan.features.map((f) => Row(
                            children: [
                              const Icon(Icons.check_circle_rounded,
                                  size: 16, color: Colors.green),
                              AppSpacing.gapXs,
                              Text(f, style: AppTypography.caption),
                            ],
                          )),
                      AppSpacing.gapMd,
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text(context.tr('Subscribing to {name}...', {'name': '${plan.name}'}))),
                            );
                          },
                          child: Text(context.tr('Subscribe Now')),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text(context.tr('Error loading subscription plans: {err}', {'err': '$err'}))),
      ),
    );
  }
}
