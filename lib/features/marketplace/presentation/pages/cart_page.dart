import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/marketplace_providers.dart';
import '../widgets/quantity_stepper_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Shopping Cart')),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: context.tr('Clear Cart'),
            onPressed: () {
              ref.read(cartNotifierProvider.notifier).clearCart();
            },
          ),
        ],
      ),
      body: cartAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.remove_shopping_cart_outlined,
                      size: 64, color: Colors.grey),
                  AppSpacing.gapMd,
                  Text(context.tr('Your Cart is Empty'), style: AppTypography.h2),
                  AppSpacing.gapXs,
                  Text(
                    context.tr('Browse our sports marketplace and add gear to your cart.'),
                    style: AppTypography.caption,
                  ),
                  AppSpacing.gapLg,
                  ElevatedButton.icon(
                    icon: const Icon(Icons.storefront_rounded),
                    label: Text(context.tr('Explore Marketplace')),
                    onPressed: () => context.go(AppRoutes.marketplace),
                  ),
                ],
              ),
            );
          }

          var subtotalPaise = 0;
          for (final i in items) {
            subtotalPaise += i.subtotalInPaise;
          }
          final deliveryFeePaise = subtotalPaise > 150000 ? 0 : 9900;
          final taxPaise = (subtotalPaise * 0.18).round();
          final totalPaise = subtotalPaise + deliveryFeePaise + taxPaise;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: AppSpacing.insetAllMd,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: AppSpacing.insetAllMd,
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.sports_baseball_rounded,
                                  color: AppColors.primary),
                            ),
                            AppSpacing.gapMd,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productSnapshot.name,
                                    style: AppTypography.h3,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (item.variantSnapshot != null)
                                    Text(
                                      context.tr('Variant: {name}', {'name': '${item.variantSnapshot!.name}'}),
                                      style: AppTypography.caption,
                                    ),
                                  AppSpacing.gapXs,
                                  Text(
                                    '₹${item.unitPriceInRupees.toStringAsFixed(0)} x ${item.quantity} = ₹${item.subtotalInRupees.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: AppColors.error, size: 20),
                                  onPressed: () {
                                    ref
                                        .read(cartNotifierProvider.notifier)
                                        .removeFromCart(item.id);
                                  },
                                ),
                                QuantityStepperWidget(
                                  quantity: item.quantity,
                                  onChanged: (newQty) {
                                    ref
                                        .read(cartNotifierProvider.notifier)
                                        .updateQuantity(item.id, newQty);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Summary Footer
              Container(
                padding: AppSpacing.insetAllLg,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Subtotal'), style: AppTypography.caption),
                        Text('₹${(subtotalPaise / 100.0).toStringAsFixed(0)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Delivery Fee'), style: AppTypography.caption),
                        Text(deliveryFeePaise == 0
                            ? context.tr('FREE')
                            : '₹${(deliveryFeePaise / 100.0).toStringAsFixed(0)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('GST Tax (18%)'), style: AppTypography.caption),
                        Text('₹${(taxPaise / 100.0).toStringAsFixed(0)}'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Total Amount'), style: AppTypography.h2),
                        Text(
                          '₹${(totalPaise / 100.0).toStringAsFixed(0)}',
                          style: AppTypography.h2
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    AppSpacing.gapMd,
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final val = await ref
                              .read(cartNotifierProvider.notifier)
                              .validateCart();
                          if (!val.isValid && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(val.changeMessages.join(' ')),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          } else if (context.mounted) {
                            context.push(AppRoutes.checkout);
                          }
                        },
                        child: Text(context.tr('Proceed to Checkout')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
      ),
    );
  }
}
