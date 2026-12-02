import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/academy_system_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

import '../../../../core/localization/app_localizations.dart';
class TrainingSessionsPage extends ConsumerWidget {
  final String academyId;

  const TrainingSessionsPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(trainingSessionsListProvider(academyId));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Upcoming Training Sessions'))),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(child: Text(context.tr('No upcoming training sessions.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final s = sessions[index];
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
                          Text(context.tr('Session #{id}', {'id': '${s.id}'}),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              s.status.name.toUpperCase(),
                              style: TextStyle(
                                  color: Colors.blue.shade900,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Start: ${s.startTime.toString().split(".")[0]}'),
                      Text('End:   ${s.endTime.toString().split(".")[0]}'),
                      Text(
                          context.tr('Capacity: {currentEnrolled} / {capacity} enrolled', {'currentEnrolled': '${s.currentEnrolled}', 'capacity': '${s.capacity}'})),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final repo = ref.read(trainingSessionRepoProvider);
                            final res = await repo.bookTrainingSession(
                              sessionId: s.id,
                              playerId: ref.read(currentUserProvider)?.id ?? '',
                              membershipId: '',
                            );
                            if (context.mounted) {
                              if (res.isSuccess) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content:
                                          Text(context.tr('Session booked successfully!'))),
                                );
                                ref.invalidate(
                                    trainingSessionsListProvider(academyId));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          context.tr('Failed: {message}', {'message': '${res.failureOrNull?.message}'}))),
                                );
                              }
                            }
                          },
                          child: Text(context.tr('Reserve Session Seat')),
                        ),
                      ),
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
