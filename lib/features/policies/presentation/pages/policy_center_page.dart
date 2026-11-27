import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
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
    final isHindi = currentLang.code == 'hi';

    final categories = isHindi
        ? const ['सभी नीतियां', 'बुकिंग एवं रिफंड', 'कानूनी एवं गोपनीयता', 'पार्टनर्स एवं वेन्यू']
        : const ['All Policies', 'Booking & Refunds', 'Legal & Privacy', 'Partners & Venues'];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          isHindi ? 'कानूनी एवं नीति केंद्र' : 'Legal & Policy Center',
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
            tooltip: isHindi ? 'ताज़ा करें' : 'Refresh Policies',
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
                              isHindi ? 'प्लेक्सेरा ट्रस्ट और प्रशासन' : 'Playxera Trust & Governance',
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
                              isHindi ? 'सत्यापित v2.5.0' : 'Verified v2.5.0',
                              style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isHindi
                            ? 'पारदर्शी प्लेटफ़ॉर्म नियम, 100%/50%/0% रिफंड शेड्यूल, DPDP डेटा सुरक्षा, और खिलाड़ियों एवं वेन्यू के लिए निष्पक्ष विवाद समाधान।'
                            : 'Clear platform rules, 100%/50%/0% refund schedules, DPDP data protection, and dispute resolution governing all players and sports venues.',
                        style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Special Highlight: Refund & Cancellation Policy Card
                _buildRefundQuickHighlight(context, isHindi),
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
                      isHindi
                          ? 'प्लेटफ़ॉर्म समझौते (${filteredPolicies.length})'
                          : 'Platform Agreements (${filteredPolicies.length})',
                      style: AppTypography.subtitle1.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      isHindi ? 'देखने के लिए टैप करें' : 'Tap to review',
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
                      child: Text(isHindi ? 'इस श्रेणी में कोई नीति नहीं मिली।' : 'No policies found in this category.'),
                    ),
                  )
                else
                  ...filteredPolicies.map((policy) => _buildPolicyCard(context, policy, isHindi)),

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
                            isHindi ? 'वैधानिक कानूनी सूचना' : 'Statutory Legal Notice',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isHindi
                            ? 'ये परिचालन नीतियां सूचना प्रौद्योगिकी अधिनियम, 2000, डिजिटल व्यक्तिगत डेटा संरक्षण (DPDP) अधिनियम, 2023 और उपभोक्ता संरक्षण (ई-कॉमर्स) नियमों के तहत शासित हैं। आधिकारिक शिकायत ईमेल: playxera99@gmail.com, हेल्पलाइन: +91 7324898732।'
                            : 'These operational policies are governed under the Information Technology Act, 2000, Digital Personal Data Protection Act, 2023, and Consumer Protection (E-Commerce) Rules, 2020. Official Grievance Email: playxera99@gmail.com, Helpline: +91 7324898732.',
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
              Text(isHindi ? 'नीतियां लोड हो रही हैं...' : 'Loading policy agreements...'),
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
                Text(isHindi ? 'नीतियां लोड करने में विफल: $err' : 'Failed to load policies: $err', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.refresh(publishedPoliciesProvider),
                  child: Text(isHindi ? 'पुनः प्रयास करें' : 'Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRefundQuickHighlight(BuildContext context, bool isHindi) {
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
              Row(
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
                  Text(
                    isHindi ? 'रिफंड और रद्दीकरण शेड्यूल' : 'Refund & Cancellation Schedule',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF14532D),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isHindi ? 'स्वचालित' : 'Automated',
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildRuleRow(
            isHindi ? 'नियम A (≥ 24 घंटे पहले)' : 'Rule A (≥ 24 Hours Notice)',
            isHindi ? '100% पूरा रिफंड' : '100% Full Refund',
            Colors.green.shade800,
          ),
          const SizedBox(height: 4),
          _buildRuleRow(
            isHindi ? 'नियम B (12 से 24 घंटे पहले)' : 'Rule B (12 to 24 Hours Notice)',
            isHindi ? '50% रिफंड (50% स्लॉट लॉक शुल्क)' : '50% Refund (50% retained)',
            Colors.orange.shade800,
          ),
          const SizedBox(height: 4),
          _buildRuleRow(
            isHindi ? 'नियम C (< 12 घंटे पहले)' : 'Rule C (< 12 Hours Notice)',
            isHindi ? '0% मानक रिफंड (आपातकालीन समीक्षा)' : '0% Standard Refund (Emergency review)',
            Colors.red.shade800,
          ),
          const SizedBox(height: 4),
          _buildRuleRow(
            isHindi ? 'नियम D (मालिक / प्लेटफ़ॉर्म रद्द)' : 'Rule D (Owner / Platform Cancel)',
            isHindi ? '100% पूरा रिफंड बिना शर्त' : '100% Full Refund unconditionally',
            Colors.blue.shade800,
          ),
          const Divider(height: 16),
          InkWell(
            onTap: () => context.push('/policies/REFUND_CANCELLATION'),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isHindi ? 'पूरे रिफंड नियम और बैंक समय-सीमा पढ़ें' : 'Read complete refund terms & bank timelines',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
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

  Widget _buildPolicyCard(BuildContext context, PolicyItem policy, bool isHindi) {
    final color = _getColorForPolicy(policy.type);
    final icon = _getIconForPolicy(policy.type);
    final title = _getLocalizedTitle(policy, isHindi);
    final summary = _getLocalizedSummary(policy, isHindi);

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
                  isHindi ? 'स्वीकृत' : 'Accepted',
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

  String _getLocalizedTitle(PolicyItem policy, bool isHindi) {
    if (!isHindi) return policy.title;
    switch (policy.type.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return 'नियम एवं शर्तें (Terms & Conditions)';
      case 'PRIVACY_POLICY':
        return 'गोपनीयता नीति (Privacy Policy)';
      case 'REFUND_CANCELLATION':
        return 'रिफंड और रद्दीकरण नीति';
      case 'BOOKING_POLICY':
        return 'ग्राउंड एवं बुकिंग नीति';
      case 'GROUND_ACADEMY_POLICY':
        return 'ग्राउंड एवं अकादमी नीति';
      case 'ORGANIZER_EVENT_POLICY':
        return 'आयोजक एवं इवेंट नीति';
      case 'SPORTS_COACH_POLICY':
        return 'स्पोर्ट्स कोच नीति';
      case 'PAYMENT_WALLET_POLICY':
        return 'भुगतान एवं वॉलेट नीति';
      case 'COMMUNITY_GUIDELINES':
        return 'सामुदायिक दिशानिर्देश';
      case 'MARKETPLACE_POLICY':
        return 'मार्केटप्लेस नीति';
      case 'PLAYER_ACCOUNT_POLICY':
        return 'खिलाड़ी एवं खाता नीति';
      default:
        return policy.title;
    }
  }

  String _getLocalizedSummary(PolicyItem policy, bool isHindi) {
    if (!isHindi) return policy.summary.isNotEmpty ? policy.summary : policy.description;
    switch (policy.type.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return 'खाता पंजीकरण, उपयोगकर्ता भूमिकाएं, खेल भावना, बुकिंग, भुगतान दायित्व, देयता सीमाएं और विवाद समाधान के नियम।';
      case 'PRIVACY_POLICY':
        return 'एकत्रित डेटा, नजदीकी वेन्यू हेतु लोकेशन का उपयोग, प्रोफाइल सुरक्षा, कार्ड विवरण न सहेजना और खाता हटाने के अधिकार।';
      case 'REFUND_CANCELLATION':
        return '24 घंटे पहले 100% रिफंड, 12-24 घंटे पहले 50% रिफंड, 12 घंटे से कम पर 0% रिफंड, वेन्यू रद्द करने पर 100% पूरा रिफंड।';
      case 'BOOKING_POLICY':
        return '10 मिनट की होल्ड टाइमर, क्यूआर कोड चेक-इन, उचित स्पोर्ट्स फुटवियर और समय की पाबंदी के नियम।';
      case 'GROUND_ACADEMY_POLICY':
        return 'वेन्यू सत्यापन, पारदर्शी मूल्य निर्धारण, फ्लडलाइट्स और सुविधाओं की उपलब्धता, और विवाद समाधान।';
      case 'ORGANIZER_EVENT_POLICY':
        return 'निष्पक्ष खेल नियम, मैच फिक्सर जनरेशन, अंपायर निर्णय, मौसम नीतियां और पुरस्कार वितरण।';
      case 'SPORTS_COACH_POLICY':
        return 'सत्यापित कोच, ऑनलाइन व ऑफलाइन सत्र, नाबालिगों की सुरक्षा और उत्पीड़न के प्रति शून्य सहनशीलता।';
      case 'PAYMENT_WALLET_POLICY':
        return 'INR मुद्रा, वॉलेट लेनदेन, 2% प्लेटफ़ॉर्म सुविधा शुल्क और 18% जीएसटी अनुपालन।';
      case 'COMMUNITY_GUIDELINES':
        return 'सम्मानजनक खेल आचरण, निष्पक्षता, खिलाड़ियों के साथ उचित व्यवहार और मंच की गरिमा।';
      case 'MARKETPLACE_POLICY':
        return 'खेल उपकरण और मर्चेंडाइज खरीद, 7 दिन की रिटर्न पॉलिसी और डिलीवरी नियम।';
      case 'PLAYER_ACCOUNT_POLICY':
        return 'खिलाड़ी प्रोफाइल, बहु-भूमिका पहुंच, प्रदर्शन सांख्यिकी और खाता सुरक्षा।';
      default:
        return policy.summary.isNotEmpty ? policy.summary : policy.description;
    }
  }
}
