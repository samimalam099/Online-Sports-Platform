import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
class PendingActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String category;
  final String actionLabel;
  final bool isApproved;
  final VoidCallback onAction;
  final VoidCallback? onReject;
  final VoidCallback? onViewDetails;

  const PendingActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.actionLabel,
    this.isApproved = false,
    required this.onAction,
    this.onReject,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isApproved
        ? Colors.green.withAlpha(isDark ? 25 : 20)
        : Colors.amber.withAlpha(isDark ? 20 : 15);
    final borderColor = isApproved
        ? Colors.green.withAlpha(100)
        : Colors.amber.withAlpha(80);

    return InkWell(
      onTap: onViewDetails,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isApproved ? Colors.green : Colors.amber,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isApproved ? Icons.check_circle_rounded : Icons.priority_high_rounded,
                color: isApproved ? Colors.white : Colors.black,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      if (onViewDetails != null)
                        const Padding(
                          padding: EdgeInsets.only(left: 4.0),
                          child: Icon(Icons.info_outline_rounded, size: 16, color: Colors.grey),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isApproved)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green),
                ),
                child: Text(
                  context.tr('APPROVED ✓'),
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                ),
              )
            else ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onAction,
                child: Text(actionLabel,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              if (onReject != null) ...[
                const SizedBox(width: 6),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.cancel_outlined, color: Colors.red, size: 22),
                  tooltip: context.tr('Reject Team'),
                  onPressed: onReject,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
