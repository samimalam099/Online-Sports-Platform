import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/booking_providers.dart';
import '../providers/academy_system_providers.dart';

class MyMembershipPage extends ConsumerWidget {
  const MyMembershipPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membershipsAsync = ref.watch(myMembershipsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Academy Memberships'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(myMembershipsProvider),
          ),
        ],
      ),
      body: membershipsAsync.when(
        data: (memberships) {
          if (memberships.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(myMembershipsProvider),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 100),
                  const Icon(Icons.block_rounded, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'Academy Memberships Disabled',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'Membership purchases have been disabled. Please book practice sessions directly.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F2942),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.go('/academies'),
                      child: const Text('Back to Academies'),
                    ),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myMembershipsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: memberships.length,
              itemBuilder: (context, index) {
                final m = memberships[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                m.academyName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: m.isActive
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                m.isActive ? 'ACTIVE' : 'DISABLED',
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
                          'Valid: ${m.startDate.toString().split(" ")[0]} to ${m.endDate.toString().split(" ")[0]}',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (m.isActive)
                              OutlinedButton(
                                onPressed: () =>
                                    context.push('/memberships/${m.id}/renew'),
                                child: const Text('Renew Plan'),
                              ),
                            if (m.isActive) const SizedBox(width: 8),
                            if (m.isActive)
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.block_rounded, size: 16),
                                label: const Text('Disable Membership'),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogCtx) => AlertDialog(
                                      title: const Text('Disable Membership'),
                                      content: Text(
                                        'Are you sure you want to disable your active membership for "${m.academyName}"?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogCtx, false),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(dialogCtx, true),
                                          child: const Text('Disable'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true && context.mounted) {
                                    final repo = ref.read(
                                      academyMembershipRepoProvider,
                                    );
                                    await repo.leaveAcademy(
                                      membershipId: m.id,
                                      reason: 'Disabled by user request',
                                    );
                                    ref.invalidate(myMembershipsProvider);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Membership disabled successfully',
                                          ),
                                        ),
                                      );
                                    }
                                  }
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
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
