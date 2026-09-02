import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/academy_management_providers.dart';
import '../providers/academy_system_providers.dart';

class MyMembershipPage extends ConsumerWidget {
  const MyMembershipPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membershipsAsync = ref.watch(playerMembershipsProvider('usr_101'));

    return Scaffold(
      appBar: AppBar(title: const Text('My Academy Memberships')),
      body: membershipsAsync.when(
        data: (memberships) {
          if (memberships.isEmpty) {
            return const Center(
                child: Text('No active academy memberships found.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: memberships.length,
            itemBuilder: (context, index) {
              final m = memberships[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(m.academyName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: m.isActive
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              m.status.name.toUpperCase(),
                              style: TextStyle(
                                color: m.isActive
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Membership #: ${m.membershipNumber}'),
                      Text('Sport: ${m.sportName} • Batch: ${m.batchName}'),
                      Text('Plan: ${m.planName}'),
                      Text(
                          'Valid: ${m.startDate.toString().split(" ")[0]} to ${m.endDate.toString().split(" ")[0]}'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: () =>
                                context.push('/memberships/${m.id}/renew'),
                            child: const Text('Renew Plan'),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () async {
                              final repo =
                                  ref.read(academyMembershipRepoProvider);
                              await repo.leaveAcademy(
                                  membershipId: m.id, reason: 'Player request');
                              ref.invalidate(
                                  playerMembershipsProvider('usr_101'));
                            },
                            child: const Text('Leave Academy',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
