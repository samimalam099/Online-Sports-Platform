import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/language_selector_modal.dart';
import '../../../../core/localization/locale_provider.dart';
import '../providers/policies_providers.dart';
import '../../domain/entities/policy_item.dart';

class PolicyCenterPage extends ConsumerStatefulWidget {
  const PolicyCenterPage({super.key});

  @override
  ConsumerState<PolicyCenterPage> createState() => _PolicyCenterPageState();
}

class _PolicyCenterPageState extends ConsumerState<PolicyCenterPage> {
  int _selectedCategoryIndex = 0;

  IconData _getIconForPolicy(String type) {
    switch (type.toUpperCase()) {
      case 'REFUND_CANCELLATION':
        return Icons.assignment_return_rounded;
      case 'TERMS_AND_CONDITIONS':
        return Icons.description_rounded;
      case 'PRIVACY_POLICY':
        return Icons.privacy_tip_rounded;
      case 'BOOKING_POLICY':
        return Icons.calendar_month_rounded;
      case 'GROUND_ACADEMY_POLICY':
        return Icons.stadium_rounded;
      case 'ORGANIZER_EVENT_POLICY':
        return Icons.emoji_events_rounded;
      case 'SPORTS_COACH_POLICY':
        return Icons.sports_rounded;
      case 'PAYMENT_WALLET_POLICY':
        return Icons.account_balance_wallet_rounded;
      case 'COMMUNITY_GUIDELINES':
        return Icons.groups_rounded;
      case 'MARKETPLACE_POLICY':
        return Icons.storefront_rounded;
      case 'PLAYER_ACCOUNT_POLICY':
        return Icons.badge_rounded;
      default:
        return Icons.gavel_rounded;
    }
  }

  Color _getColorForPolicy(String type) {
    switch (type.toUpperCase()) {
      case 'REFUND_CANCELLATION':
        return const Color(0xFF0D9488); // Teal
      case 'TERMS_AND_CONDITIONS':
        return const Color(0xFF2563EB); // Indigo/Blue
      case 'PRIVACY_POLICY':
        return const Color(0xFF7C3AED); // Purple
      case 'BOOKING_POLICY':
        return const Color(0xFFEA580C); // Orange
      case 'GROUND_ACADEMY_POLICY':
        return const Color(0xFF16A34A); // Green
      case 'ORGANIZER_EVENT_POLICY':
        return const Color(0xFFD97706); // Amber
      case 'SPORTS_COACH_POLICY':
        return const Color(0xFF0284C7); // Sky
      case 'PAYMENT_WALLET_POLICY':
        return const Color(0xFF059669); // Emerald
      default:
        return AppColors.primary;
    }
  }

  bool _matchesCategory(PolicyItem policy, int categoryIndex) {
    if (categoryIndex == 0) return true;
    final t = policy.type.toUpperCase();
    if (categoryIndex == 1) {
      return t == 'REFUND_CANCELLATION' || t == 'BOOKING_POLICY' || t == 'PAYMENT_WALLET_POLICY';
    } else if (categoryIndex == 2) {
      return t == 'TERMS_AND_CONDITIONS' || t == 'PRIVACY_POLICY' || t == 'COMMUNITY_GUIDELINES' || t == 'PLAYER_ACCOUNT_POLICY';
    } else if (categoryIndex == 3) {
      return t == 'GROUND_ACADEMY_POLICY' || t == 'ORGANIZER_EVENT_POLICY' || t == 'SPORTS_COACH_POLICY' || t == 'MARKETPLACE_POLICY';
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final policiesAsync = ref.watch(publishedPoliciesProvider);
    final currentLang = ref.watch(currentLanguageProvider);

    final categories = [
      context.tr('All Policies'),
      context.tr('Booking & Refunds'),
      context.tr('Legal & Privacy'),
      context.tr('Partners & Venues'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.tr('legal_policy_center'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => showLanguageSelectorModal(context, ref),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary.withAlpha(50)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(currentLang.flag, style: const TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Text(
                        currentLang.code.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.tr('Refresh Policies'),
            onPressed: () => ref.invalidate(publishedPoliciesProvider),
          ),
        ],
      ),
      body: policiesAsync.when(
        data: (policies) {
          final filteredPolicies = policies.where((p) => _matchesCategory(p, _selectedCategoryIndex)).toList();

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(publishedPoliciesProvider),
            child: ListView(
              padding: AppSpacing.insetAllMd,
              children: [
                // Top Hero Card
                Container(
                  padding: AppSpacing.insetAllLg,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0F172A),
                        Color(0xFF1E293B),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.shield_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              context.tr('Playxera Trust & Governance'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withAlpha(35),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF10B981)),
                            ),
                            child: Text(
                              context.tr('Verified v2.5.0'),
                              style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('Clear platform rules, 100%/50%/0% refund schedules, DPDP data protection, and dispute resolution governing all players and sports venues.'),
                        style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Special Highlight: Refund & Cancellation Policy Card
                _buildRefundQuickHighlight(context),
                const SizedBox(height: AppSpacing.md),

                // Category Filter Bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(categories.length, (idx) {
                      final isSelected = _selectedCategoryIndex == idx;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(categories[idx]),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey.shade800,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected ? AppColors.primary : Colors.grey.shade300,
                            ),
                          ),
                          onSelected: (val) {
                            if (val) setState(() => _selectedCategoryIndex = idx);
                          },
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr('Platform Agreements ({count})', {'count': '${filteredPolicies.length}'}),
                      style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      context.tr('Tap to review'),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                if (filteredPolicies.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Center(
                      child: Text(context.tr('No policies found in this category.')),
                    ),
                  )
                else
                  ...filteredPolicies.map((policy) => _buildPolicyCard(context, policy)),

                const SizedBox(height: AppSpacing.lg),

                // Legal Disclaimer Footer
                Container(
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.gavel_rounded, size: 16, color: Colors.grey.shade700),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('Statutory Legal Notice'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('These operational policies are governed under the Information Technology Act, 2000, Digital Personal Data Protection Act, 2023, and Consumer Protection (E-Commerce) Rules, 2020. Official Grievance Email: playxera99@gmail.com, Helpline: +91 7324898732.'),
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 11, height: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          );
        },
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(context.tr('Loading policy agreements...')),
            ],
          ),
        ),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                Text(context.tr('Failed to load policies: {error}', {'error': '$err'}), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.refresh(publishedPoliciesProvider),
                  child: Text(context.tr('retry')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRefundQuickHighlight(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: AppSpacing.insetAllMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.assignment_return_rounded, color: Color(0xFF16A34A), size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('Refund & Cancellation Schedule'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF14532D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  context.tr('Automated'),
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildRuleRow(
            context.tr('Rule A (≥ 24 Hours Notice)'),
            context.tr('100% Full Refund'),
            Colors.green.shade800,
          ),
          const SizedBox(height: 4),
          _buildRuleRow(
            context.tr('Rule B (12 to 24 Hours Notice)'),
            context.tr('50% Refund (50% retained)'),
            Colors.orange.shade800,
          ),
          const SizedBox(height: 4),
          _buildRuleRow(
            context.tr('Rule C (< 12 Hours Notice)'),
            context.tr('0% Standard Refund (Emergency review)'),
            Colors.red.shade800,
          ),
          const SizedBox(height: 4),
          _buildRuleRow(
            context.tr('Rule D (Owner / Platform Cancel)'),
            context.tr('100% Full Refund unconditionally'),
            Colors.blue.shade800,
          ),
          const Divider(height: 16),
          InkWell(
            onTap: () => context.push('/policies/REFUND_CANCELLATION'),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    context.tr('Read complete refund terms & bank timelines'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF16A34A)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleRow(String rule, String outcome, Color color) {
    return Row(
      children: [
        Icon(Icons.check_circle_outline_rounded, size: 14, color: color),
        const SizedBox(width: 6),
        Text(
          '$rule: ',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: color),
        ),
        Expanded(
          child: Text(
            outcome,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPolicyCard(BuildContext context, PolicyItem policy) {
    final color = _getColorForPolicy(policy.type);
    final icon = _getIconForPolicy(policy.type);
    final title = _getLocalizedTitle(context, policy);
    final summary = _getLocalizedSummary(context, policy);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        onTap: () => context.push('/policies/${policy.type}'),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            if (policy.hasAccepted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Text(
                  context.tr('Accepted'),
                  style: TextStyle(fontSize: 10, color: Colors.green.shade800, fontWeight: FontWeight.bold),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'v${policy.version}',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.3),
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      ),
    );
  }

  String _getLocalizedTitle(BuildContext context, PolicyItem policy) {
    switch (policy.type.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return context.tr('terms_conditions');
      case 'PRIVACY_POLICY':
        return context.tr('privacy_policy');
      case 'REFUND_CANCELLATION':
        return context.tr('refund_policy');
      case 'BOOKING_POLICY':
        return context.tr('booking_policy');
      case 'GROUND_ACADEMY_POLICY':
        return context.tr('Ground & Academy Policy');
      case 'ORGANIZER_EVENT_POLICY':
        return context.tr('Organizer & Event Policy');
      case 'SPORTS_COACH_POLICY':
        return context.tr('Sports Coach Policy');
      case 'PAYMENT_WALLET_POLICY':
        return context.tr('Payment & Wallet Policy');
      case 'COMMUNITY_GUIDELINES':
        return context.tr('Community Guidelines');
      case 'MARKETPLACE_POLICY':
        return context.tr('Marketplace Policy');
      case 'PLAYER_ACCOUNT_POLICY':
        return context.tr('Player & Account Policy');
      default:
        return context.tr(policy.title);
    }
  }

  String _getLocalizedSummary(BuildContext context, PolicyItem policy) {
    switch (policy.type.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return context.tr('policy_summary_terms');
      case 'PRIVACY_POLICY':
        return context.tr('policy_summary_privacy');
      case 'REFUND_CANCELLATION':
        return context.tr('policy_summary_refund');
      case 'BOOKING_POLICY':
        return context.tr('policy_summary_booking');
      case 'GROUND_ACADEMY_POLICY':
        return context.tr('policy_summary_ground_academy');
      case 'ORGANIZER_EVENT_POLICY':
        return context.tr('policy_summary_organizer');
      case 'SPORTS_COACH_POLICY':
        return context.tr('policy_summary_coach');
      case 'PAYMENT_WALLET_POLICY':
        return context.tr('policy_summary_payment');
      case 'COMMUNITY_GUIDELINES':
        return context.tr('policy_summary_community');
      case 'MARKETPLACE_POLICY':
        return context.tr('policy_summary_marketplace');
      case 'PLAYER_ACCOUNT_POLICY':
        return context.tr('policy_summary_player');
      default:
        final raw = policy.summary.isNotEmpty ? policy.summary : policy.description;
        return context.tr(raw);
    }
  }
}
