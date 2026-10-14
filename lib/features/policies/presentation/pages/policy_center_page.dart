import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/policies_providers.dart';
import '../../domain/entities/policy_item.dart';

class PolicyCenterPage extends ConsumerWidget {
  const PolicyCenterPage({super.key});

  IconData _getIconForPolicy(String type) {
    switch (type.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return Icons.description_outlined;
      case 'PRIVACY_POLICY':
        return Icons.privacy_tip_outlined;
      case 'REFUND_CANCELLATION':
        return Icons.assignment_return_outlined;
      case 'BOOKING_POLICY':
        return Icons.calendar_month_outlined;
      case 'GROUND_ACADEMY_POLICY':
        return Icons.stadium_outlined;
      case 'ORGANIZER_EVENT_POLICY':
        return Icons.emoji_events_outlined;
      case 'SPORTS_COACH_POLICY':
        return Icons.sports_outlined;
      case 'PAYMENT_WALLET_POLICY':
        return Icons.account_balance_wallet_outlined;
      case 'COMMUNITY_GUIDELINES':
        return Icons.groups_outlined;
      case 'MARKETPLACE_POLICY':
        return Icons.storefront_outlined;
      case 'PLAYER_ACCOUNT_POLICY':
        return Icons.badge_outlined;
      default:
        return Icons.gavel_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final policiesAsync = ref.watch(publishedPoliciesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Legal & Policy Center'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(publishedPoliciesProvider),
          ),
        ],
      ),
      body: policiesAsync.when(
        data: (policies) {
          if (policies.isEmpty) {
            return const Center(child: Text('No policies currently published.'));
          }

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(publishedPoliciesProvider),
            child: ListView(
              padding: AppSpacing.insetAllMd,
              children: [
                // Header Banner
                Container(
                  padding: AppSpacing.insetAllLg,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withAlpha(200),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield_rounded, color: Colors.white, size: 28),
                          SizedBox(width: 8),
                          Text(
                            'Playxera Trust & Safety',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Transparent guidelines, fair refund timelines, and consumer protections governing all players, venues, coaches, and organizers.',
                        style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Special Highlight: Refund & Cancellation Policy Card
                _buildRefundQuickHighlight(context),
                const SizedBox(height: AppSpacing.md),

                Text(
                  'Official Platform Policies',
                  style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.xs),

                ...policies.map((policy) => _buildPolicyCard(context, policy)),

                const SizedBox(height: AppSpacing.lg),

                // Legal Disclaimer Footer
                Container(
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Legal Compliance Notice',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'These policies represent the operating agreements of Playxera under applicable Indian law, including the Information Technology Act, 2000 and Digital Personal Data Protection Act, 2023. Grievance Officer: grievance@playxera.com.',
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 11, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text('Failed to load policies: $err'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.refresh(publishedPoliciesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRefundQuickHighlight(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.amber, width: 1.5),
      ),
      color: Colors.amber.shade50,
      child: Padding(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.currency_rupee_rounded, color: Colors.brown, size: 22),
                const SizedBox(width: 6),
                Text(
                  'Ground Booking Refund Rules',
                  style: AppTypography.subtitle1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.brown.shade900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildRulePill(
              'Rule A (>= 24 Hours)',
              '100% Full Refund',
              Colors.green.shade700,
            ),
            const SizedBox(height: 4),
            _buildRulePill(
              'Rule B (12 to 24 Hours)',
              '50% Refund (50% retained)',
              Colors.orange.shade800,
            ),
            const SizedBox(height: 4),
            _buildRulePill(
              'Rule C (< 12 Hours)',
              '0% Standard Refund (Admin review for emergencies)',
              Colors.red.shade800,
            ),
            const SizedBox(height: 4),
            _buildRulePill(
              'Rule D (Owner / Organizer Cancel)',
              '100% Full Refund unconditionally',
              Colors.blue.shade800,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Read Full Refund Policy'),
                onPressed: () => context.push('/policies/REFUND_CANCELLATION'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRulePill(String title, String subtitle, Color color) {
    return Row(
      children: [
        Icon(Icons.check_circle_outline_rounded, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          '$title: ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color),
        ),
        Expanded(
          child: Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildPolicyCard(BuildContext context, PolicyItem policy) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withAlpha(25),
          child: Icon(_getIconForPolicy(policy.type), color: AppColors.primary),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                policy.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            if (policy.hasAccepted)
              const Chip(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                label: Text('Accepted', style: TextStyle(fontSize: 10, color: Colors.green)),
                backgroundColor: Color(0xFFE8F5E9),
                side: BorderSide.none,
              )
            else
              Chip(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                label: Text('v${policy.version}', style: const TextStyle(fontSize: 10)),
                side: BorderSide.none,
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            policy.summary.isNotEmpty ? policy.summary : policy.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push('/policies/${policy.type}'),
      ),
    );
  }
}
