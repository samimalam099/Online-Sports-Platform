import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/platform_report.dart';
import '../providers/admin_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class ReportCenterPage extends ConsumerWidget {
  const ReportCenterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(adminReportsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Platform Report Center')),
      ),
      body: reportsAsync.when(
        data: (reports) {
          if (reports.isEmpty) {
            return Center(child: Text(context.tr('No active platform reports.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final r = reports[index];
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
                            label: Text(r.category,
                                style: const TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.bold)),
                            backgroundColor: Colors.red.withAlpha(20),
                          ),
                          Chip(
                            label: Text(r.status.name.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.bold)),
                            backgroundColor: Colors.orange.withAlpha(20),
                          ),
                        ],
                      ),
                      AppSpacing.gapSm,
                      Text(
                          context.tr('Target: {toUpperCase} (ID: {targetId})', {'toUpperCase': '${r.targetType.toUpperCase()}', 'targetId': '${r.targetId}'}),
                          style: AppTypography.h3),
                      AppSpacing.gapXs,
                      Text(r.description, style: AppTypography.bodyMedium),
                      AppSpacing.gapSm,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              context.tr('Reported: {substring}', {'substring': '${r.createdAt.toString().substring(0, 16)}'}),
                              style: AppTypography.caption),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () {
                                  ref
                                      .read(
                                          adminReportsNotifierProvider.notifier)
                                      .updateStatus(
                                        reportId: r.id,
                                        newStatus: ReportStatus.dismissed,
                                        assignedTo: 'usr_admin_1',
                                        notes: 'Dismissed as non-actionable.',
                                      );
                                },
                                child: Text(context.tr('Dismiss'),
                                    style: TextStyle(color: Colors.grey)),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  ref
                                      .read(
                                          adminReportsNotifierProvider.notifier)
                                      .updateStatus(
                                        reportId: r.id,
                                        newStatus: ReportStatus.resolved,
                                        assignedTo: 'usr_admin_1',
                                        notes:
                                            'Action taken and issue resolved.',
                                      );
                                },
                                child: Text(context.tr('Mark Resolved')),
                              ),
                            ],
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
        error: (err, _) => Center(child: Text(context.tr('Error loading reports: {err}', {'err': '$err'}))),
      ),
    );
  }
}
