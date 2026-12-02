import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/academy_system_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyBatchesPage extends ConsumerWidget {
  final String academyId;

  const AcademyBatchesPage({super.key, required this.academyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batchesAsync = ref.watch(academyBatchesListProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Academy Training Batches')),
      ),
      body: batchesAsync.when(
        data: (batches) {
          if (batches.isEmpty) {
            return Center(child: Text(context.tr('No active batches available.')));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: batches.length,
            itemBuilder: (context, index) {
              final b = batches[index];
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
                          Text(b.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: b.isFull
                                  ? Colors.red.shade100
                                  : Colors.green.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              b.isFull
                                  ? context.tr('FULL')
                                  : context.tr('{availableSeats} Seats Left', {'availableSeats': '${b.availableSeats}'}),
                              style: TextStyle(
                                color: b.isFull
                                    ? Colors.red.shade800
                                    : Colors.green.shade800,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                          context.tr('Sport: {sportName} • Level: {level} • Age: {ageGroup}', {'sportName': '${b.sportName}', 'level': '${b.level}', 'ageGroup': '${b.ageGroup}'})),
                      Text('Days: ${b.daysOfWeek.join(", ")}'),
                      Text(context.tr('Time: {startTime} - {endTime}', {'startTime': '${b.startTime}', 'endTime': '${b.endTime}'})),
                      if (b.coachName != null) Text(context.tr('Coach: {coachName}', {'coachName': '${b.coachName}'})),
                      const SizedBox(height: 8),
                      Text('₹${b.price.toStringAsFixed(0)} / ${b.pricePeriod}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.blue)),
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
