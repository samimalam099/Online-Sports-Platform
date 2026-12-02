import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/admin_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AuditLogsPage extends ConsumerWidget {
  const AuditLogsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auditLogsAsync = ref.watch(adminAuditLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Immutable Audit Logs')),
      ),
      body: auditLogsAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return Center(child: Text(context.tr('No audit logs recorded yet.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index];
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
                          Text(log.action, style: AppTypography.h3),
                          Text(log.timestamp.toString().substring(0, 16),
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey.shade600)),
                        ],
                      ),
                      AppSpacing.gapXs,
                      Text(context.tr('Performed by Actor: {actorUserId}', {'actorUserId': '${log.actorUserId}'}),
                          style: AppTypography.caption),
                      Text(
                          context.tr('Target Entity: {toUpperCase} (ID: {entityId})', {'toUpperCase': '${log.entityType.toUpperCase()}', 'entityId': '${log.entityId}'}),
                          style: AppTypography.caption),
                      AppSpacing.gapSm,
                      Container(
                        width: double.infinity,
                        padding: AppSpacing.insetAllSm,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          context.tr('Justification / Reason: {reason}', {'reason': '${log.reason}'}),
                          style: AppTypography.bodyMedium,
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
        error: (err, _) =>
            Center(child: Text(context.tr('Error loading audit logs: {err}', {'err': '$err'}))),
      ),
    );
  }
}
