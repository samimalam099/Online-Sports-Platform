import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tournament_providers.dart';

class RescheduleApprovalPage extends ConsumerWidget {
  final String tournamentId;
  const RescheduleApprovalPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(rescheduleRequestsProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Match Postponement Requests')),
      body: requestsAsync.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const Center(
                child: Text('No pending rescheduling requests.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final r = requests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Match ID: ${r.matchId}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Chip(
                            label: Text(r.status.toUpperCase()),
                            backgroundColor: r.status == 'approved'
                                ? Colors.green.shade100
                                : Colors.amber.shade100,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Requested By: ${r.requestedBy}'),
                      Text('Original Time: ${r.oldTime}'),
                      Text('Requested Time: ${r.newTime}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.blue)),
                      const SizedBox(height: 4),
                      Text('Reason: "${r.reason}"',
                          style: const TextStyle(fontStyle: FontStyle.italic)),
                      if (r.status == 'pending') ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () async {
                                final repo =
                                    ref.read(tournamentRepositoryProvider);
                                await repo.approveRescheduleRequest(r.id);
                                ref.invalidate(
                                    rescheduleRequestsProvider(tournamentId));
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Reschedule Request Approved!')),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white),
                              child: const Text('Approve Reschedule'),
                            ),
                          ],
                        ),
                      ],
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
