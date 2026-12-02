import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class RescheduleApprovalPage extends ConsumerWidget {
  final String tournamentId;
  const RescheduleApprovalPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(rescheduleRequestsProvider(tournamentId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Match Postponement Requests'))),
      body: requestsAsync.when(
        data: (requests) {
          if (requests.isEmpty) {
            return Center(
                child: Text(context.tr('No pending rescheduling requests.')));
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
                          Text(context.tr('Match ID: {matchId}', {'matchId': '${r.matchId}'}),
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
                      Text(context.tr('Requested By: {requestedBy}', {'requestedBy': '${r.requestedBy}'})),
                      Text(context.tr('Original Time: {oldTime}', {'oldTime': '${r.oldTime}'})),
                      Text(context.tr('Requested Time: {newTime}', {'newTime': '${r.newTime}'}),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.blue)),
                      const SizedBox(height: 4),
                      Text(context.tr('Reason: "{reason}"', {'reason': '${r.reason}'}),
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
                                    SnackBar(
                                        content: Text(
                                            context.tr('Reschedule Request Approved!'))),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white),
                              child: Text(context.tr('Approve Reschedule')),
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
        error: (err, stack) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }
}
