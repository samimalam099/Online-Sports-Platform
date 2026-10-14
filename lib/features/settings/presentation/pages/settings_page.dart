import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Settings & Preferences',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: AppSpacing.insetAllMd,
        children: [
          // User quick info tile if logged in
          if (user != null)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(5),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: AppSpacing.insetAllMd,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary.withAlpha(25),
                    child: Text(
                      (user.name.isNotEmpty ? user.name[0] : 'U').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name.isNotEmpty ? user.name : 'Playxera User',
                          style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.phone.isNotEmpty ? user.phone : (user.email ?? ''),
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Text(
                      user.activeRole.name.toUpperCase(),
                      style: TextStyle(
                        color: Colors.blue.shade800,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.lg),

          // Section 1: Legal & Compliance (Centralized Policy System)
          _buildSectionHeader('LEGAL & POLICIES'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  icon: Icons.shield_rounded,
                  iconColor: AppColors.primary,
                  title: 'Legal & Policy Center',
                  subtitle: 'Review all 11 user, booking, organizer, coach & refund policies',
                  badge: 'Full Suite',
                  onTap: () => context.push(AppRoutes.policies),
                ),
                Divider(height: 1, indent: 56, color: Colors.grey.shade200),
                _buildSettingsTile(
                  icon: Icons.assignment_return_rounded,
                  iconColor: const Color(0xFF0D9488),
                  title: 'Refund & Cancellation Policy',
                  subtitle: 'Fair 100%, 50%, 0% time-based refund schedule & dispute rules',
                  badge: '100% / 50%',
                  onTap: () => context.push('/policies/REFUND_CANCELLATION'),
                ),
                Divider(height: 1, indent: 56, color: Colors.grey.shade200),
                _buildSettingsTile(
                  icon: Icons.description_rounded,
                  iconColor: const Color(0xFF2563EB),
                  title: 'Terms & Conditions',
                  subtitle: 'User service agreement, liability, and platform operations',
                  onTap: () => context.push('/policies/TERMS_AND_CONDITIONS'),
                ),
                Divider(height: 1, indent: 56, color: Colors.grey.shade200),
                _buildSettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  iconColor: const Color(0xFF7C3AED),
                  title: 'Privacy Policy & Consent',
                  subtitle: 'Data governance, DPDP compliance, and cookie safeguards',
                  onTap: () => context.push('/policies/PRIVACY_POLICY'),
                ),
                Divider(height: 1, indent: 56, color: Colors.grey.shade200),
                _buildSettingsTile(
                  icon: Icons.stadium_rounded,
                  iconColor: const Color(0xFFEA580C),
                  title: 'Ground & Booking Policy',
                  subtitle: 'Reservation holds, slot timing, check-in QR & turf regulations',
                  onTap: () => context.push('/policies/BOOKING_POLICY'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section 2: Account & Preferences
          _buildSectionHeader('PREFERENCES & NOTIFICATIONS'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  icon: Icons.notifications_none_rounded,
                  iconColor: Colors.amber.shade800,
                  title: 'Notification Preferences',
                  subtitle: 'Match updates, booking alerts, and promo reminders',
                  onTap: () => context.push(AppRoutes.notificationSettings),
                ),
                Divider(height: 1, indent: 56, color: Colors.grey.shade200),
                _buildSettingsTile(
                  icon: Icons.language_rounded,
                  iconColor: Colors.blue.shade700,
                  title: 'Language / भाषा',
                  subtitle: 'English / हिंदी policy & interface toggle',
                  onTap: () => context.push(AppRoutes.policies),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section 3: Help & Dispute Resolution
          _buildSectionHeader('SUPPORT & DISPUTE REVIEW'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  icon: Icons.support_agent_rounded,
                  iconColor: const Color(0xFF16A34A),
                  title: 'Customer Support & Grievance',
                  subtitle: 'Reach out for refund inquiries or grievance redressal',
                  onTap: () => _showGrievanceBottomSheet(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Footer info
          Center(
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_rounded, size: 16, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Playxera Sports Platform v2.5.0',
                      style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Legally compliant & governed by Playxera Fair Play Policies',
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: AppTypography.caption.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
          letterSpacing: 1.1,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? badge,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withAlpha(22),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: iconColor.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: iconColor.withAlpha(50)),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
            ),
        ],
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  void _showGrievanceBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: AppSpacing.insetAllLg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.support_agent_rounded, color: AppColors.primary, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Customer Support & Grievance',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(height: 20),
              const Text(
                'Playxera Grievance Redressal Officer',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Designated under the Information Technology Act, 2000 and Digital Personal Data Protection Act, 2023.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 12),
              Container(
                padding: AppSpacing.insetAllMd,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _buildGrievanceRow(Icons.email_outlined, 'Grievance Email', 'grievance@playxera.com'),
                    const Divider(height: 16),
                    _buildGrievanceRow(Icons.phone_outlined, 'Helpline Phone', '+91 9999999999'),
                    const Divider(height: 16),
                    _buildGrievanceRow(Icons.access_time_rounded, 'Resolution SLA', '24h Acknowledgment, 15 days resolution'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.policy_rounded, size: 18),
                  label: const Text('Open Legal & Policy Center'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push(AppRoutes.policies);
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGrievanceRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}
