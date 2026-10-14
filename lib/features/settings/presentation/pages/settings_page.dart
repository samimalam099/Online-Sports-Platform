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
      appBar: AppBar(
        title: const Text('Settings & Preferences'),
        centerTitle: false,
      ),
      body: ListView(
        padding: AppSpacing.insetAllMd,
        children: [
          // User quick info tile if logged in
          if (user != null)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Padding(
                padding: AppSpacing.insetAllMd,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primary.withAlpha(30),
                      child: Text(
                        (user.name.isNotEmpty ? user.name[0] : 'U').toUpperCase(),
                        style: const TextStyle(
                          fontSize: 20,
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
                          Text(
                            user.phone.isNotEmpty ? user.phone : (user.email ?? ''),
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: AppSpacing.md),

          // Section 1: Legal & Compliance (Centralized Policy System)
          _buildSectionHeader('LEGAL & POLICIES'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  icon: Icons.policy_rounded,
                  iconColor: AppColors.primary,
                  title: 'Legal & Policy Center',
                  subtitle: 'Review all 11 user, booking, organizer, coach & refund policies',
                  badge: 'Full Suite',
                  onTap: () => context.push(AppRoutes.policies),
                ),
                const Divider(height: 1, indent: 56),
                _buildSettingsTile(
                  icon: Icons.currency_rupee_rounded,
                  iconColor: Colors.teal,
                  title: 'Refund & Cancellation Policy',
                  subtitle: 'Fair 100%, 50%, 0% time-based refund schedule & dispute rules',
                  onTap: () => context.push('/policies/REFUND_CANCELLATION'),
                ),
                const Divider(height: 1, indent: 56),
                _buildSettingsTile(
                  icon: Icons.description_outlined,
                  iconColor: Colors.indigo,
                  title: 'Terms & Conditions',
                  subtitle: 'User service agreement, liability, and platform operations',
                  onTap: () => context.push('/policies/TERMS_AND_CONDITIONS'),
                ),
                const Divider(height: 1, indent: 56),
                _buildSettingsTile(
                  icon: Icons.security_rounded,
                  iconColor: Colors.deepPurple,
                  title: 'Privacy Policy & Consent',
                  subtitle: 'Data governance, DPDP compliance, and cookie safeguards',
                  onTap: () => context.push('/policies/PRIVACY_POLICY'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Section 2: Account & Preferences
          _buildSectionHeader('PREFERENCES & NOTIFICATIONS'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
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
                const Divider(height: 1, indent: 56),
                _buildSettingsTile(
                  icon: Icons.language_rounded,
                  iconColor: Colors.blue,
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
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  icon: Icons.support_agent_rounded,
                  iconColor: Colors.green,
                  title: 'Customer Support & Grievance',
                  subtitle: 'Reach out for refund inquiries or grievance redressal',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Contact support at support@playxera.com or via Policy Center'),
                      ),
                    );
                  },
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
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withAlpha(25),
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
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
