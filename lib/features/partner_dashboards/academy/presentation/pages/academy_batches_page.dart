import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../domain/entities/batch.dart';
import '../../../presentation/providers/partner_providers.dart';

class AcademyBatchesPage extends ConsumerWidget {
  const AcademyBatchesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const academyId = 'acad_1';
    final batchesAsync = ref.watch(academyBatchesProvider(academyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academy Training Batches'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateBatchDialog(context, ref, academyId),
        icon: const Icon(Icons.add),
        label: const Text('Create Batch'),
      ),
      body: batchesAsync.when(
        data: (batches) {
          if (batches.isEmpty) {
            return const Center(child: Text('No active training batches.'));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: batches.length,
            itemBuilder: (context, index) {
              final b = batches[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(b.name, style: AppTypography.h2),
                          Chip(
                            label: Text(
                              b.isFull ? 'FULL' : 'ACTIVE',
                              style: const TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                            backgroundColor: b.isFull
                                ? Colors.red.shade100
                                : Colors.green.shade100,
                          ),
                        ],
                      ),
                      AppSpacing.gapXs,
                      Text('Schedule: ${b.schedule}',
                          style: AppTypography.bodyMedium),
                      Text(
                          'Capacity: ${b.currentEnrollment} / ${b.capacity} Players Enrolled',
                          style: AppTypography.caption),
                      AppSpacing.gapSm,
                      Text('Fee: ₹${b.priceInRupees} / Month',
                          style: AppTypography.h3
                              .copyWith(color: AppColors.primary)),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading batches: $err')),
      ),
    );
  }

  void _showCreateBatchDialog(
      BuildContext context, WidgetRef ref, String academyId) {
    final nameCtrl = TextEditingController();
    final capacityCtrl = TextEditingController(text: '15');
    final scheduleCtrl =
        TextEditingController(text: 'Mon, Wed, Fri 07:00-08:30 AM');
    final feeCtrl = TextEditingController(text: '3000');

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Create New Batch'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Batch Name *'),
                ),
                TextField(
                  controller: capacityCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Max Capacity *'),
                ),
                TextField(
                  controller: scheduleCtrl,
                  decoration: const InputDecoration(labelText: 'Schedule *'),
                ),
                TextField(
                  controller: feeCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Monthly Fee (₹) *'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final batch = Batch(
                  id: 'batch_${DateTime.now().millisecondsSinceEpoch}',
                  academyId: academyId,
                  sportId: 'cricket',
                  name: nameCtrl.text.trim(),
                  capacity: int.tryParse(capacityCtrl.text) ?? 15,
                  schedule: scheduleCtrl.text.trim(),
                  priceInRupees: double.tryParse(feeCtrl.text) ?? 3000.0,
                );
                await ref
                    .read(academyBatchesProvider(academyId).notifier)
                    .createBatch(batch);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: const Text('Create Batch'),
            ),
          ],
        );
      },
    );
  }
}
