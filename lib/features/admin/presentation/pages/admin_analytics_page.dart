import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/admin_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AdminAnalyticsPage extends ConsumerStatefulWidget {
  const AdminAnalyticsPage({super.key});

  @override
  ConsumerState<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends ConsumerState<AdminAnalyticsPage> {
  String _dateRange = '30d';

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(adminAnalyticsProvider(_dateRange));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Platform Analytics')),
      ),
      body: Column(
        children: [
          // Date Range Selector
          Padding(
            padding: AppSpacing.insetAllMd,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: Text(context.tr('Today')),
                  selected: _dateRange == 'today',
                  onSelected: (s) {
                    if (s) setState(() => _dateRange = 'today');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('7 Days')),
                  selected: _dateRange == '7d',
                  onSelected: (s) {
                    if (s) setState(() => _dateRange = '7d');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('30 Days')),
                  selected: _dateRange == '30d',
                  onSelected: (s) {
                    if (s) setState(() => _dateRange = '30d');
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(context.tr('90 Days')),
                  selected: _dateRange == '90d',
                  onSelected: (s) {
                    if (s) setState(() => _dateRange = '90d');
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: analyticsAsync.when(
              data: (metrics) {
                return SingleChildScrollView(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Platform Activity Growth'), style: AppTypography.h2),
                      AppSpacing.gapMd,
                      _buildAnalyticsTile(
                          'New User Registrations',
                          '${metrics.newRegistrations}',
                          Icons.person_add_rounded,
                          Colors.green),
                      _buildAnalyticsTile(
                          'Active Users',
                          '${metrics.activeUsers}',
                          Icons.trending_up_rounded,
                          Colors.blue),
                      _buildAnalyticsTile(
                          'Marketplace Orders',
                          '${metrics.totalOrders}',
                          Icons.shopping_cart_rounded,
                          Colors.orange),
                      _buildAnalyticsTile(
                          'Total Revenue',
                          '₹${metrics.totalRevenueInRupees.toStringAsFixed(2)}',
                          Icons.payments_rounded,
                          AppColors.primary),
                      _buildAnalyticsTile(
                          'Tournaments Active',
                          '${metrics.totalTournaments}',
                          Icons.emoji_events_rounded,
                          Colors.purple),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text(context.tr('Error loading analytics: {err}', {'err': '$err'}))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTile(
      String title, String value, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(20),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: AppTypography.h3),
        trailing: Text(value, style: AppTypography.h2.copyWith(color: color)),
      ),
    );
  }
}
