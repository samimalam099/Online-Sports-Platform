import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/verification_queue_item.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_status_badge.dart';
import '../widgets/venue_inspection_modal.dart';

import '../../../../core/localization/app_localizations.dart';
class VerificationCenterPage extends ConsumerStatefulWidget {
  const VerificationCenterPage({super.key});

  @override
  ConsumerState<VerificationCenterPage> createState() =>
      _VerificationCenterPageState();
}

class _VerificationCenterPageState
    extends ConsumerState<VerificationCenterPage> {
  String? _selectedEntityType;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final queueAsync = ref.watch(adminVerificationNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Verification Queue')),
      ),
      body: Column(
        children: [
          // Search Filter Field
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: context.tr('Search verification requests by name or city...'),
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.insetAllMd,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(context.tr('All Requests')),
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
                  label: Text(context.tr('Academies')),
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
                  label: Text(context.tr('Coaches')),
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
                  label: Text(context.tr('Sellers')),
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
              data: (rawItems) {
                final query = _searchController.text.trim().toLowerCase();
                final items = query.isEmpty
                    ? rawItems
                    : rawItems.where((i) {
                        final name = i.entityName.toLowerCase();
                        final type = i.entityType.toLowerCase();
                        return name.contains(query) || type.contains(query);
                      }).toList();

                if (items.isEmpty) {
                  return Center(
                      child: Text(context.tr('No verification requests match criteria.')));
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
                                Text(context.tr('Priority: {priority}', {'priority': '${v.priority}'}),
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                            AppSpacing.gapSm,
                            Text(v.entityName, style: AppTypography.h2),
                            AppSpacing.gapXs,
                            Text(context.tr('Document: {verificationType}', {'verificationType': '${v.verificationType}'}),
                                style: AppTypography.bodyMedium),
                            Text(
                                context.tr('Submitted: {substring}', {'substring': '${v.submittedAt.toString().substring(0, 16)}'}),
                                style: AppTypography.caption),
                            AppSpacing.gapMd,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _showReviewModal(context, v,
                                      isApprove: false),
                                  child: Text(context.tr('Reject'),
                                      style: TextStyle(color: AppColors.error)),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => _showReviewModal(context, v,
                                      isApprove: true),
                                  child: Text(context.tr('Approve')),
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
                  Center(child: Text(context.tr('Error loading queue: {err}', {'err': '$err'}))),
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
              Text(context.tr('Target Entity: {entityName}', {'entityName': '${item.entityName}'})),
              AppSpacing.gapMd,
              TextField(
                controller: reasonController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: isApprove
                      ? context.tr('Approval Notes (Optional)')
                      : context.tr('Rejection Reason *'),
                  hintText: context.tr('Enter justification for audit log...'),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(context.tr('Cancel')),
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
              child: Text(isApprove ? context.tr('Confirm Approval') : context.tr('Confirm Rejection')),
            ),
          ],
        );
      },
    );
  }
}
