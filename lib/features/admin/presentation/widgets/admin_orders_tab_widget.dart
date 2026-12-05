import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

class AdminOrdersTabWidget extends StatelessWidget {
  final List<Map<String, dynamic>> orders;
  final bool isLoading;
  final TextEditingController searchController;
  final String selectedStatus;
  final List<String> statusFilters;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onSearchChanged;
  final Function(String orderId, String status) onUpdateOrderStatus;

  const AdminOrdersTabWidget({
    super.key,
    required this.orders,
    required this.isLoading,
    required this.searchController,
    required this.selectedStatus,
    required this.statusFilters,
    required this.onStatusChanged,
    required this.onSearchChanged,
    required this.onUpdateOrderStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Search & Status Filters
          TextField(
            controller: searchController,
            onChanged: (_) => onSearchChanged(),
            decoration: InputDecoration(
              hintText: context.tr('Search order ID or buyer name...'),
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: statusFilters.map((st) {
                final isSelected = st == selectedStatus;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(context.tr(st)),
                    selected: isSelected,
                    onSelected: (_) => onStatusChanged(st),
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : null,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 11,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Orders List
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (orders.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: Column(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('No orders found'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final o = orders[idx];
                final id = (o['id'] ?? '').toString();
                final totalAmount = (o['totalAmount'] as num?)?.toDouble() ?? 0.0;
                final status = (o['status'] ?? 'PENDING').toString();
                final itemsCount = (o['items'] is List)
                    ? (o['items'] as List).length
                    : 1;

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order #${id.substring(0, id.length > 8 ? 8 : id.length)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              context.tr('{itemsCount} items • ₹{totalAmount}', {
                                'itemsCount': '$itemsCount',
                                'totalAmount': totalAmount.toStringAsFixed(0),
                              }),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DropdownButton<String>(
                        value: statusFilters.contains(status)
                            ? status
                            : 'PENDING',
                        underline: const SizedBox(),
                        items: statusFilters
                            .where((s) => s != 'ALL')
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    context.tr(s),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) onUpdateOrderStatus(id, val);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
