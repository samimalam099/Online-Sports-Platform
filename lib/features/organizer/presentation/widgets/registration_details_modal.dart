import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/organizer_dashboard_data.dart';

import '../../../../core/localization/app_localizations.dart';
class RegistrationDetailsModal extends StatelessWidget {
  final PendingActionItem item;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const RegistrationDetailsModal({
    super.key,
    required this.item,
    this.onApprove,
    this.onReject,
  });

  static Future<void> show(
    BuildContext context, {
    required PendingActionItem item,
    VoidCallback? onApprove,
    VoidCallback? onReject,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RegistrationDetailsModal(
        item: item,
        onApprove: onApprove,
        onReject: onReject,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final roster = item.rosterPlayers ?? [];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.82,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modal Handle & Header
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(100),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.groups_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.teamName ?? item.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Event: ${item.tournamentName ?? "Tournament"}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.isApproved
                        ? Colors.green.withAlpha(30)
                        : Colors.amber.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: item.isApproved ? Colors.green : Colors.amber,
                    ),
                  ),
                  child: Text(
                    item.isApproved ? context.tr('APPROVED ✓') : context.tr('PENDING APPROVAL'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: item.isApproved ? Colors.green : Colors.amber[800],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 16),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Captain & Contact Info
                    Text(
                      context.tr('Registration & Captain Overview'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withAlpha(40)),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            icon: Icons.person_rounded,
                            label: context.tr('Captain Name'),
                            value: item.captainName ?? 'Not specified',
                          ),
                          const Divider(height: 16),
                          _buildDetailRow(
                            icon: Icons.phone_rounded,
                            label: context.tr('Captain Contact Phone'),
                            value: item.captainMobile?.isNotEmpty == true
                                ? item.captainMobile!
                                : 'Contact Available',
                          ),
                          const Divider(height: 16),
                          _buildDetailRow(
                            icon: Icons.pin_drop_rounded,
                            label: context.tr('Home Location / City'),
                            value: item.title.contains(':')
                                ? item.title.split(':').last.trim()
                                : 'Registered Squad',
                          ),
                          const Divider(height: 16),
                          _buildDetailRow(
                            icon: Icons.receipt_long_rounded,
                            label: context.tr('Registration ID'),
                            value: item.id,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section 2: Team Members & Roster Players
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.tr('Team Members & Roster ({length} Players)', {'length': '${roster.length}'}),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        if (roster.isNotEmpty)
                          Chip(
                            avatar: const Icon(Icons.verified_user_rounded,
                                size: 14, color: Colors.green),
                            label: Text(context.tr('Verified Roster'),
                                style: TextStyle(fontSize: 10)),
                            backgroundColor: Colors.green.withAlpha(20),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (roster.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0F172A)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.badge_outlined, size: 36, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              context.tr('Standard Team Squad Registration'),
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text(
                              context.tr('Captain registered team squad for event participation.'),
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: roster.length,
                        itemBuilder: (context, index) {
                          final p = roster[index];
                          final name = p['name']?.toString() ?? 'Player';
                          final role = p['role']?.toString() ?? 'Team Member';
                          final playerCode =
                              p['playerCode']?.toString() ?? 'PX-IND-901234';
                          final mobile = p['contactNo']?.toString() ?? '';
                          final iconStr = p['icon']?.toString() ?? '🏃';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF0F172A)
                                  : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.withAlpha(30)),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppColors.primary.withAlpha(30),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(Icons.check_circle_rounded,
                                              size: 14, color: Colors.green),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Text(
                                            '$iconStr $role',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '• $playerCode',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (mobile.isNotEmpty)
                                  Text(
                                    mobile,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Modal Bottom Actions (Approve / Reject)
            if (!item.isApproved)
              Row(
                children: [
                  if (onReject != null) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          onReject!();
                        },
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: Text(context.tr('Reject Team')),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (onApprove != null)
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          onApprove!();
                        },
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(context.tr('Approve Team Registration')),
                      ),
                    ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.tr('Close Details')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
