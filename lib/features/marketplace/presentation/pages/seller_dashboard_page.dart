import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/marketplace_providers.dart';

class SellerDashboardPage extends ConsumerWidget {
  final String sellerId;

  const SellerDashboardPage({
    super.key,
    required this.sellerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync =
        ref.watch(sellerDashboardAnalyticsProvider(sellerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Dashboard'),
      ),
      body: analyticsAsync.when(
        data: (analytics) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overview & Performance',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildStatCard(
                        'Total Revenue',
                        '₹${analytics.totalSalesInRupees.toStringAsFixed(0)}',
                        Icons.payments,
                        Colors.green),
                    _buildStatCard(
                        'Orders Count',
                        '${analytics.totalOrdersCount}',
                        Icons.shopping_bag,
                        Colors.blue),
                    _buildStatCard(
                        'Active Products',
                        '${analytics.activeProductsCount}',
                        Icons.inventory_2,
                        Colors.purple),
                    _buildStatCard(
                        'Low Stock Items',
                        '${analytics.lowStockCount}',
                        Icons.warning_amber,
                        Colors.orange),
                    _buildStatCard(
                        'Conversion Rate',
                        '${analytics.conversionRatePercentage}%',
                        Icons.trending_up,
                        Colors.teal),
                    _buildStatCard(
                        'Returns Requested',
                        '${analytics.returnRequestsCount}',
                        Icons.assignment_return,
                        Colors.red),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Quick Management Actions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.list_alt, color: Colors.blue),
                  title: const Text('Manage Seller Orders'),
                  subtitle: const Text(
                      'View incoming orders and update fulfillment status'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, '/seller/orders',
                      arguments: sellerId),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.inventory, color: Colors.purple),
                  title: const Text('Manage Products'),
                  subtitle: const Text(
                      'Add, edit, or remove catalog items and variants'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, '/seller/products',
                      arguments: sellerId),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.warehouse, color: Colors.orange),
                  title: const Text('Manage Inventory & Stock'),
                  subtitle: const Text(
                      'Update variant quantities and stock alert thresholds'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, '/seller/inventory',
                      arguments: sellerId),
                ),
                const SizedBox(height: 24),
                if (analytics.topProducts.isNotEmpty) ...[
                  const Text(
                    'Top Selling Products',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...analytics.topProducts.map((p) => ListTile(
                        leading: CircleAvatar(
                          child: Text(p.productName.substring(0, 1)),
                        ),
                        title: Text(p.productName,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${p.totalUnitsSold} units sold'),
                        trailing: Text(
                            '₹${p.totalRevenueInRupees.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green)),
                      )),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('Error loading seller dashboard: $err')),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
