import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/verification_queue_item.dart';
import '../providers/admin_providers.dart';

class VerificationCenterPage extends ConsumerStatefulWidget {
  const VerificationCenterPage({super.key});

  @override
  ConsumerState<VerificationCenterPage> createState() =>
      _VerificationCenterPageState();
}

class _VerificationCenterPageState
    extends ConsumerState<VerificationCenterPage> {
  String? _selectedEntityType;

  @override
  Widget build(BuildContext context) {
    final queueAsync = ref.watch(adminVerificationNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification Queue'),
      ),
      body: Column(
        children: [
          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All Requests'),
                  selected: _selectedEntityType == null,
                  onSelected: (sel) {
                    if (sel) {
                      setState(() => _selectedEntityType = null);
                      ref
                          .read(adminVerificationNotifierProvider.notifier)
                          .loadQueue(entityType: null);
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Academies'),
                  selected: _selectedEntityType == 'academy',
                  onSelected: (sel) {
                    if (sel) {
                      setState(() => _selectedEntityType = 'academy');
                      ref
                          .read(adminVerificationNotifierProvider.notifier)
                          .loadQueue(entityType: 'academy');
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Coaches'),
                  selected: _selectedEntityType == 'coach',
                  onSelected: (sel) {
                    if (sel) {
                      setState(() => _selectedEntityType = 'coach');
                      ref
                          .read(adminVerificationNotifierProvider.notifier)
                          .loadQueue(entityType: 'coach');
                    }
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Sellers'),
                  selected: _selectedEntityType == 'seller',
                  onSelected: (sel) {
                    if (sel) {
                      setState(() => _selectedEntityType = 'seller');
                      ref
                          .read(adminVerificationNotifierProvider.notifier)
                          .loadQueue(entityType: 'seller');
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: queueAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return const Center(
                      child: Text('No verification requests pending.'));
                }

                return ListView.builder(
                  padding: AppSpacing.insetAllMd,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final v = items[index];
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
                                Chip(
                                  label: Text(v.entityType.toUpperCase(),
                                      style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold)),
                                  backgroundColor:
                                      AppColors.primary.withAlpha(20),
                                ),
                                Text('Priority: ${v.priority}',
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                            AppSpacing.gapSm,
                            Text(v.entityName, style: AppTypography.h2),
                            AppSpacing.gapXs,
                            Text('Document: ${v.verificationType}',
                                style: AppTypography.bodyMedium),
                            Text(
                                'Submitted: ${v.submittedAt.toString().substring(0, 16)}',
                                style: AppTypography.caption),
                            AppSpacing.gapMd,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _showReviewModal(context, v,
                                      isApprove: false),
                                  child: const Text('Reject',
                                      style: TextStyle(color: AppColors.error)),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => _showReviewModal(context, v,
                                      isApprove: true),
                                  child: const Text('Approve'),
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
              error: (err, _) =>
                  Center(child: Text('Error loading queue: $err')),
            ),
          ),
        ],
      ),
    );
  }

  void _showReviewModal(BuildContext context, VerificationQueueItem item,
      {required bool isApprove}) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text('${isApprove ? "Approve" : "Reject"} Verification'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Target Entity: ${item.entityName}'),
              AppSpacing.gapMd,
              TextField(
                controller: reasonController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: isApprove
                      ? 'Approval Notes (Optional)'
                      : 'Rejection Reason *',
                  hintText: 'Enter justification for audit log...',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isApprove ? AppColors.primary : AppColors.error,
              ),
              onPressed: () async {
                if (!isApprove && reasonController.text.trim().isEmpty) return;

                if (isApprove) {
                  await ref
                      .read(adminVerificationNotifierProvider.notifier)
                      .approve(
                        itemId: item.id,
                        reviewedBy: 'usr_admin_1',
                        reason: reasonController.text.trim(),
                      );
                } else {
                  await ref
                      .read(adminVerificationNotifierProvider.notifier)
                      .reject(
                        itemId: item.id,
                        reviewedBy: 'usr_admin_1',
                        reason: reasonController.text.trim(),
                      );
                }
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: Text(isApprove ? 'Confirm Approval' : 'Confirm Rejection'),
            ),
          ],
        );
      },
    );
  }
}
