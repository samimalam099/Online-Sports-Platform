import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../policies/presentation/providers/policies_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AdminRefundReviewPage extends ConsumerStatefulWidget {
  const AdminRefundReviewPage({super.key});

  @override
  ConsumerState<AdminRefundReviewPage> createState() => _AdminRefundReviewPageState();
}

class _AdminRefundReviewPageState extends ConsumerState<AdminRefundReviewPage> {
  final List<String> _statusFilters = [
    'ALL',
    'PENDING',
    'APPROVED',
    'PROCESSED',
    'REJECTED',
    'FAILED',
    'OVERRIDDEN'
  ];

  @override
  Widget build(BuildContext context) {
    final currentStatus = ref.watch(adminRefundsFilterStatusProvider);
    final refundsAsync = ref.watch(adminRefundsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Refund & Claims Review')),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.tr('Refresh'),
            onPressed: () => ref.invalidate(adminRefundsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: _statusFilters.map((s) {
                final isSelected = currentStatus == s;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(s),
                    selected: isSelected,
                    onSelected: (_) {
                      ref.read(adminRefundsFilterStatusProvider.notifier).state = s;
                    },
                    selectedColor: AppColors.primary.withAlpha(40),
                    checkmarkColor: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: refundsAsync.when(
              data: (res) {
                final list = (res['data'] as List?) ?? [];
                if (list.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox_outlined, size: 54, color: AppColors.textSecondary.withAlpha(120)),
                        const SizedBox(height: 12),
                        Text(
                          context.tr('No refund requests matching "{currentStatus}"', {'currentStatus': '$currentStatus'}),
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: AppSpacing.insetAllMd,
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    final item = Map<String, dynamic>.from(list[i]);
                    return _buildRefundCard(item);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text(context.tr('Error loading refunds: {err}', {'err': '$err'}), textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(adminRefundsProvider),
                        child: Text(context.tr('Retry')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefundCard(Map<String, dynamic> item) {
    final id = item['id']?.toString() ?? '';
    final bookingId = item['bookingId']?.toString() ?? 'N/A';
    final status = item['status']?.toString() ?? 'PENDING';
    final amountPaise = (item['amountPaise'] as num?)?.toInt() ?? 0;
    final refundPaise = (item['refundPaise'] as num?)?.toInt() ?? 0;
    final retainedPaise = (item['retainedPaise'] as num?)?.toInt() ?? 0;
    final percent = (item['refundPercent'] as num?)?.toDouble() ?? 0.0;
    final reason = item['reason']?.toString() ?? 'No reason supplied';
    final user = item['user'] is Map ? item['user'] : null;
    final userName = user?['name']?.toString() ?? user?['phoneNumber']?.toString() ?? 'Customer';

    final Color statusColor;
    switch (status) {
      case 'APPROVED':
      case 'PROCESSED':
        statusColor = AppColors.primaryGreen;
        break;
      case 'REJECTED':
      case 'FAILED':
        statusColor = AppColors.error;
        break;
      case 'OVERRIDDEN':
        statusColor = Colors.purple;
        break;
      default:
        statusColor = Colors.orange;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    context.tr('Booking: {bookingId}', {'bookingId': '$bookingId'}),
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withAlpha(100)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('User: {userName}', {'userName': '$userName'}),
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric('Paid', '₹${(amountPaise / 100).toStringAsFixed(0)}'),
                _buildMetric('Eligible Refund (${percent.toStringAsFixed(0)}%)',
                    '₹${(refundPaise / 100).toStringAsFixed(0)}',
                    color: AppColors.primaryGreen),
                _buildMetric('Retained', '₹${(retainedPaise / 100).toStringAsFixed(0)}',
                    color: AppColors.error),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('Reason: "{reason}"', {'reason': '$reason'}),
              style: AppTypography.caption.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
            if (status == 'PENDING') ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => _openReviewDialog(id, 'REJECT'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(context.tr('Reject')),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => _openReviewDialog(id, 'OVERRIDE'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.purple,
                      side: const BorderSide(color: Colors.purple),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(context.tr('Override %')),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _openReviewDialog(id, 'APPROVE'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(context.tr('Approve')),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption.copyWith(fontSize: 10, color: AppColors.textSecondary)),
        Text(
          value,
          style: AppTypography.bodySmall.copyWith(
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Future<void> _openReviewDialog(String refundId, String defaultAction) async {
    final reasonController = TextEditingController();
    final overridePercentController = TextEditingController(text: '100');
    String selectedAction = defaultAction;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              title: Text(ctx.tr('Review Refund Request ({selectedAction})', {'selectedAction': '$selectedAction'})),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: selectedAction,
                      decoration: InputDecoration(labelText: ctx.tr('Action')),
                      items: [
                        DropdownMenuItem(value: 'APPROVE', child: Text(ctx.tr('Approve (Standard Rate)'))),
                        DropdownMenuItem(value: 'OVERRIDE', child: Text(ctx.tr('Admin Override Rate'))),
                        DropdownMenuItem(value: 'REJECT', child: Text(ctx.tr('Reject Request'))),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedAction = val);
                        }
                      },
                    ),
                    if (selectedAction == 'OVERRIDE') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: overridePercentController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Override Refund Percentage (0 - 100%)'),
                          suffixText: '%',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Mandatory Review Rationale / Notes'),
                        hintText: ctx.tr('e.g. Verified genuine medical emergency or bad weather condition'),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text(ctx.tr('Cancel')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final reason = reasonController.text.trim();
                    if (reason.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ctx.tr('Please enter review rationale / reason'))),
                      );
                      return;
                    }

                    double? overridePercent;
                    if (selectedAction == 'OVERRIDE') {
                      overridePercent = double.tryParse(overridePercentController.text.trim());
                      if (overridePercent == null || overridePercent < 0 || overridePercent > 100) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(ctx.tr('Override percentage must be between 0 and 100'))),
                        );
                        return;
                      }
                    }

                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      final ds = ref.read(policiesRemoteDataSourceProvider);
                      await ds.adminReviewRefund(
                        id: refundId,
                        action: selectedAction,
                        reason: reason,
                        overrideRefundPercent: overridePercent,
                        notes: 'Admin review completed via console',
                      );
                      if (dialogCtx.mounted) {
                        Navigator.pop(dialogCtx);
                      }
                      ref.invalidate(adminRefundsProvider);
                      messenger.showSnackBar(
                        SnackBar(content: Text(ctx.tr('Refund request {selectedAction} successfully', {'selectedAction': '$selectedAction'}))),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(ctx.tr('Failed to review refund: {e}', {'e': '$e'}))),
                      );
                    }
                  },
                  child: Text(ctx.tr('Submit Decision')),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
