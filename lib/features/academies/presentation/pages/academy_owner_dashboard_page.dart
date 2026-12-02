import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyOwnerDashboardPage extends ConsumerWidget {
  const AcademyOwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Academy Owner & Admin Dashboard'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _buildStatCard('Active Members', '48', Colors.blue),
              _buildStatCard('Active Batches', '6', Colors.green),
            ],
          ),
          Row(
            children: [
              _buildStatCard('Monthly Revenue', '₹1,20,000', Colors.purple),
              _buildStatCard('Attendance Rate', '92%', Colors.orange),
            ],
          ),
          const SizedBox(height: 20),
          Text(context.tr('Management Actions'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.group, color: Colors.blue),
            title: Text(context.tr('Manage Batches & Capacity')),
            subtitle: Text(context.tr('Configure age groups, coaches & seats')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.card_membership, color: Colors.purple),
            title: Text(context.tr('Manage Membership Plans')),
            subtitle: Text(context.tr('Monthly, Quarterly & Annual pricing')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.campaign, color: Colors.amber),
            title: Text(context.tr('Create Announcement')),
            subtitle: Text(context.tr('Broadcast notices to all members')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(title,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
