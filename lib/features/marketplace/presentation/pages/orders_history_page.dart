import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class OrdersHistoryPage extends ConsumerStatefulWidget {
  const OrdersHistoryPage({super.key});

  @override
  ConsumerState<OrdersHistoryPage> createState() => _OrdersHistoryPageState();
}

class _OrdersHistoryPageState extends ConsumerState<OrdersHistoryPage> {
  MarketplaceOrderStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(marketplaceOrdersProvider(_selectedStatus));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('My Orders')),
      ),
      body: Column(
        children: [
          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(context.tr('All Orders')),
                  selected: _selectedStatus == null,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedStatus = null);
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('Confirmed')),
                  selected: _selectedStatus == MarketplaceOrderStatus.confirmed,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() =>
                          _selectedStatus = MarketplaceOrderStatus.confirmed);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('Shipped')),
                  selected: _selectedStatus == MarketplaceOrderStatus.shipped,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() =>
                          _selectedStatus = MarketplaceOrderStatus.shipped);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('Delivered')),
                  selected: _selectedStatus == MarketplaceOrderStatus.delivered,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() =>
                          _selectedStatus = MarketplaceOrderStatus.delivered);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('Cancelled')),
                  selected: _selectedStatus == MarketplaceOrderStatus.cancelled,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() =>
                          _selectedStatus = MarketplaceOrderStatus.cancelled);
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: ordersAsync.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.receipt_long_outlined,
                            size: 64, color: Colors.grey),
                        AppSpacing.gapMd,
                        Text(context.tr('No Orders Found'), style: AppTypography.h2),
                        AppSpacing.gapXs,
                        Text(
                          context.tr('Place an order in the sports marketplace to track it here.'),
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: AppSpacing.insetAllMd,
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final o = orders[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withAlpha(20),
                          child: const Icon(Icons.shopping_bag_rounded,
                              color: AppColors.primary),
                        ),
                        title: Text(o.orderNumber, style: AppTypography.h3),
                        subtitle: Text(
                          context.tr('Date: {substring} • Status: {toUpperCase}', {'substring': '${o.createdAt.toString().substring(0, 10)}', 'toUpperCase': '${o.orderStatus.name.toUpperCase()}'}),
                          style: AppTypography.caption,
                        ),
                        trailing: Text(
                          '₹${o.totalInRupees.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        onTap: () {
                          context.push(
                            AppRoutes.orderDetail.replaceAll(':id', o.id),
                          );
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text(context.tr('Error loading orders: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }
}
