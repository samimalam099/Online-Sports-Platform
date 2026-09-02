import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PlayerAcademyDashboardPage extends ConsumerWidget {
  const PlayerAcademyDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Player Academy Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.blue.shade50,
            child: const ListTile(
              leading: Icon(Icons.star, color: Colors.amber, size: 36),
              title: Text('Apex Sports Academy',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text('Active Member • Badminton Morning Batch'),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.card_membership, color: Colors.blue),
            title: const Text('My Memberships'),
            subtitle: const Text('View plans, status, and renewals'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/my-memberships'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.fact_check, color: Colors.green),
            title: const Text('My Attendance'),
            subtitle: const Text('Track session attendance percentage'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/my-attendance'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.sports_tennis, color: Colors.purple),
            title: const Text('Book Academy Facilities'),
            subtitle: const Text('Courts, nets, & practice areas'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/academies/academy_101/facilities'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.fitness_center, color: Colors.orange),
            title: const Text('Training Sessions'),
            subtitle: const Text('View schedule & reserve seats'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                context.push('/academies/academy_101/training-sessions'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.campaign, color: Colors.amber),
            title: const Text('Academy Announcements'),
            subtitle: const Text('Stay updated on notices & trials'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/academies/academy_101/announcements'),
          ),
        ],
      ),
    );
  }
}
