import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/localization/locale_provider.dart';
import '../providers/policies_providers.dart';

class PolicyDetailPage extends ConsumerStatefulWidget {
  final String policyType;

  const PolicyDetailPage({super.key, required this.policyType});

  @override
  ConsumerState<PolicyDetailPage> createState() => _PolicyDetailPageState();
}

class _PolicyDetailPageState extends ConsumerState<PolicyDetailPage> {
  bool? _isHindiSelectedOverride;
  bool _isAccepting = false;

  bool _isHindiActive(WidgetRef ref) {
    if (_isHindiSelectedOverride != null) {
      return _isHindiSelectedOverride!;
    }
    final locale = ref.watch(localeProvider);
    return locale.languageCode == 'hi' || locale.languageCode == 'hinglish';
  }

  @override
  Widget build(BuildContext context) {
    final policyAsync = ref.watch(policyDetailProvider(widget.policyType));
    final isHindi = _isHindiActive(ref);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          _formatTitle(widget.policyType, isHindi),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Container(
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
                      onTap: () {
                        if (isHindi) setState(() => _isHindiSelectedOverride = false);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: !isHindi ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          'EN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: !isHindi ? Colors.white : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
                      onTap: () {
                        if (!isHindi) setState(() => _isHindiSelectedOverride = true);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isHindi ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          'हिंदी',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isHindi ? Colors.white : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: policyAsync.when(
        data: (policy) {
          final effectiveText =
              '${policy.effectiveDate.day.toString().padLeft(2, '0')}/${policy.effectiveDate.month.toString().padLeft(2, '0')}/${policy.effectiveDate.year}';
          final rawHindi = policy.contentHindi;
          final hasRichHindi = rawHindi != null && rawHindi.trim().length > 150;
          final displayText = isHindi
              ? (hasRichHindi ? rawHindi : _getRichHindiPolicy(widget.policyType, policy.content))
              : policy.content;

          final isRefundPolicy = widget.policyType.toUpperCase() == 'REFUND_CANCELLATION';

          return Column(
            children: [
              // Version & Metadata Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Text(
                            'v${policy.version}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isHindi ? 'प्रभावी: $effectiveText' : 'Effective: $effectiveText',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (policy.hasAccepted)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_rounded, size: 14, color: Colors.green.shade700),
                            const SizedBox(width: 4),
                            Text(
                              isHindi ? 'स्वीकृत' : 'Accepted',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Text(
                          isHindi ? 'अनिवार्य' : 'Mandatory',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Main Document Reader
              Expanded(
                child: SingleChildScrollView(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Visual Refund Matrix if Refund Policy
                      if (isRefundPolicy) ...[
                        _buildRefundScheduleMatrix(isHindi),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      // Executive Summary Card
                      if (policy.summary.isNotEmpty) ...[
                        Container(
                          padding: AppSpacing.insetAllMd,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF1D4ED8)),
                                  const SizedBox(width: 6),
                                  Text(
                                    isHindi ? 'कार्यकारी सारांश' : 'Executive Summary',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1D4ED8),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isHindi
                                    ? _getHindiSummary(widget.policyType, policy.summary)
                                    : policy.summary,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.45,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // Structured Markdown Content
                      _buildStructuredContent(displayText),

                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),

              // Bottom Acceptance Action Bar
              if (!policy.hasAccepted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isHindi ? 'प्लेटफ़ॉर्म नियम समझौता' : 'Platform Terms Agreement',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                isHindi
                                    ? 'डिजिटल व्यक्तिगत डेटा और आईटी अधिनियम के तहत सहमति आवश्यक'
                                    : 'Consent required under Digital Personal Data & IT Act',
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: _isAccepting
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.check_circle_outline_rounded, size: 16),
                          label: Text(
                            _isAccepting
                                ? (isHindi ? 'सहेज रहे हैं...' : 'Saving...')
                                : (isHindi ? 'नीति स्वीकार करें' : 'Accept Policy'),
                          ),
                          onPressed: _isAccepting
                              ? null
                              : () async {
                                  setState(() => _isAccepting = true);
                                  try {
                                    final ds = ref.read(policiesRemoteDataSourceProvider);
                                    await ds.recordAcceptance(policy.versionId);
                                    ref.invalidate(policyDetailProvider(widget.policyType));
                                    ref.invalidate(publishedPoliciesProvider);

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isHindi
                                                ? '✅ नीति सफलतापूर्वक स्वीकृत की गई।'
                                                : '✅ ${policy.title} accepted successfully.',
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Error: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) setState(() => _isAccepting = false);
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Loading policy document...'),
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
                Text('Failed to load policy: $err', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.refresh(policyDetailProvider(widget.policyType)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Visual Schedule Cards for Ground Cancellations
  Widget _buildRefundScheduleMatrix(bool isHindi) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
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
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D9488).withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.schedule_rounded, color: Color(0xFF0D9488), size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isHindi ? 'प्लेक्सेरा समय-आधारित रिफंड तालिका' : 'Playxera Time-Based Refund Matrix',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Rule A: 100%
          _buildTierCard(
            rule: isHindi ? 'नियम A' : 'Rule A',
            condition: isHindi ? '≥ 24 घंटे पहले सूचना' : '≥ 24 Hours Notice',
            percentage: isHindi ? '100% पूरा रिफंड' : '100% Refund',
            desc: isHindi
                ? 'ग्राहक को पूरा रिफंड मिलेगा। कोई कटौती नहीं।'
                : 'Customer receives full refund. Zero retention fee.',
            color: Colors.green,
            icon: Icons.check_circle_rounded,
          ),
          const SizedBox(height: 8),

          // Rule B: 50%
          _buildTierCard(
            rule: isHindi ? 'नियम B' : 'Rule B',
            condition: isHindi ? '12 से 24 घंटे पहले सूचना' : '12 to 24 Hours Notice',
            percentage: isHindi ? '50% रिफंड' : '50% Refund',
            desc: isHindi
                ? '50% रिफंड उपयोगकर्ता को, 50% ग्राउंड/प्लेटफ़ॉर्म शुल्क।'
                : '50% refunded to user, 50% retained by ground/platform.',
            color: Colors.orange,
            icon: Icons.pie_chart_outline_rounded,
          ),
          const SizedBox(height: 8),

          // Rule C: 0%
          _buildTierCard(
            rule: isHindi ? 'नियम C' : 'Rule C',
            condition: isHindi ? '< 12 घंटे पहले सूचना' : '< 12 Hours Notice',
            percentage: isHindi ? '0% मानक रिफंड' : '0% Standard Refund',
            desc: isHindi
                ? 'अंतिम समय में रद्दीकरण। आपात स्थिति में एडमिन समीक्षा उपलब्ध।'
                : 'Late cancellation. Admin review available for medical/force majeure emergencies.',
            color: Colors.red,
            icon: Icons.cancel_outlined,
          ),
          const SizedBox(height: 8),

          // Rule D: Owner Cancel
          _buildTierCard(
            rule: isHindi ? 'नियम D' : 'Rule D',
            condition: isHindi ? 'मालिक / प्लेटफ़ॉर्म रद्द' : 'Owner / Platform Cancel',
            percentage: isHindi ? '100% पूरा रिफंड' : '100% Full Refund',
            desc: isHindi
                ? 'वेन्यू बंद होने या रद्द करने पर तुरंत बिना शर्त 100% रिफंड।'
                : 'Unconditional immediate refund if venue closes or cancels.',
            color: Colors.blue,
            icon: Icons.verified_user_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildTierCard({
    required String rule,
    required String condition,
    required String percentage,
    required String desc,
    required MaterialColor color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color.shade700, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$rule: $condition',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color.shade900),
                    ),
                    Text(
                      percentage,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color.shade800),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(fontSize: 11, color: color.shade900.withAlpha(200)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Structured Markdown Content Parser & Styler
  Widget _buildStructuredContent(String text) {
    final lines = text.split('\n');
    final widgets = <Widget>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 6));
        continue;
      }

      if (line.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: Text(
              line.substring(2).trim(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        );
      } else if (line.startsWith('### ')) {
        widgets.add(
          Container(
            margin: const EdgeInsets.only(top: 14, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: const Border(
                left: BorderSide(color: AppColors.primary, width: 4),
              ),
            ),
            child: Text(
              line.substring(4).trim(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        );
      } else if (line.startsWith('#### ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Text(
              line.substring(5).trim(),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        );
      } else if (line.startsWith('---')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Colors.grey.shade300, height: 1),
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        final content = line.substring(2).trim();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6, right: 8),
                  child: Icon(Icons.circle, size: 5, color: AppColors.primary),
                ),
                Expanded(
                  child: _buildRichText(content),
                ),
              ],
            ),
          ),
        );
      } else if (RegExp(r'^\d+\.\s').hasMatch(line)) {
        final match = RegExp(r'^\d+\.\s').firstMatch(line)!;
        final numPrefix = line.substring(0, match.end);
        final content = line.substring(match.end).trim();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  numPrefix,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildRichText(content),
                ),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _buildRichText(line),
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: AppSpacing.insetAllMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: widgets,
      ),
    );
  }

  // Parse inline markdown bold (**bold**) and regular text
  Widget _buildRichText(String text) {
    final spans = <TextSpan>[];
    final parts = text.split('**');

    for (int i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      final isBold = i % 2 == 1;
      spans.add(
        TextSpan(
          text: parts[i],
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? Colors.black87 : Colors.grey.shade800,
          ),
        ),
      );
    }

    return Text.rich(TextSpan(children: spans));
  }

  String _formatTitle(String rawType, bool isHindi) {
    if (isHindi) {
      switch (rawType.toUpperCase()) {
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
          return 'प्लेटफ़ॉर्म नीतियां';
      }
    }
    switch (rawType.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return 'Terms & Conditions';
      case 'PRIVACY_POLICY':
        return 'Privacy Policy';
      case 'REFUND_CANCELLATION':
        return 'Refund & Cancellation Policy';
      case 'BOOKING_POLICY':
        return 'Ground & Booking Policy';
      case 'GROUND_ACADEMY_POLICY':
        return 'Ground & Academy Policy';
      case 'ORGANIZER_EVENT_POLICY':
        return 'Organizer & Event Policy';
      case 'SPORTS_COACH_POLICY':
        return 'Sports Coach Policy';
      case 'PAYMENT_WALLET_POLICY':
        return 'Payment & Wallet Policy';
      case 'COMMUNITY_GUIDELINES':
        return 'Community Guidelines';
      case 'MARKETPLACE_POLICY':
        return 'Marketplace Policy';
      case 'PLAYER_ACCOUNT_POLICY':
        return 'Player & Account Policy';
      default:
        return 'Platform Policy';
    }
  }

  String _getHindiSummary(String rawType, String fallback) {
    switch (rawType.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return 'खाता पंजीकरण, उपयोगकर्ता भूमिकाएं, खेल भावना, बुकिंग, भुगतान दायित्व, देयता सीमाएं और विवाद समाधान के नियम।';
      case 'PRIVACY_POLICY':
        return 'एकत्रित डेटा, नजदीकी वेन्यू हेतु लोकेशन का उपयोग, प्रोफाइल सुरक्षा, कार्ड विवरण न सहेजना और खाता हटाने के अधिकार।';
      case 'REFUND_CANCELLATION':
        return '24 घंटे पहले 100% रिफंड, 12-24 घंटे पहले 50% रिफंड, 12 घंटे से कम पर 0% रिफंड, वेन्यू रद्द करने पर 100% पूरा रिफंड।';
      case 'BOOKING_POLICY':
        return '10 मिनट की होल्ड टाइमर, क्यूआर कोड चेक-इन, उचित स्पोर्ट्स फुटवियर और समय की पाबंदी के नियम।';
      default:
        return fallback;
    }
  }

  String _getRichHindiPolicy(String rawType, String fallback) {
    switch (rawType.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return '''# प्लेक्सेरा नियम एवं शर्तें

**प्रभावी तिथि:** 14 अक्टूबर, 2026
**संस्करण:** 1.0 (कानूनी और संचालन हेतु मान्य)

### 1. नियमों की स्वीकृति
प्लेक्सेरा ("प्लेटफ़ॉर्म", "हम", या "हमारा") में आपका स्वागत है। प्लेक्सेरा एक ऑनलाइन स्पोर्ट्स मैनेजमेंट और ग्राउंड बुकिंग प्लेटफ़ॉर्म है। प्लेक्सेरा मोबाइल ऐप का उपयोग या एक्सेस करके, आप इन नियमों और शर्तों ("नियम") से बंधे रहने के लिए सहमत होते हैं। यदि आप सहमत नहीं हैं, तो कृपया प्लेटफ़ॉर्म का उपयोग न करें।

### 2. पात्रता और उपयोगकर्ता भूमिकाएं
2.1 **आयु सीमा:** भारतीय अनुबंध अधिनियम, 1872 के अनुसार आपकी आयु कम से कम 18 वर्ष होनी चाहिए अथवा नाबालिग होने की स्थिति में कानूनी अभिभावक/माता-पिता की सहमति होनी चाहिए।
2.2 **उपयोगकर्ता भूमिकाएं:** प्लेटफ़ॉर्म निम्नलिखित समर्पित भूमिकाएं प्रदान करता है:
- **खिलाड़ी (Players):** खेल मैदान खोजें, स्लॉट बुक करें, टूर्नामेंट में भाग लें, प्रदर्शन ट्रैक करें और कोचिंग प्राप्त करें।
- **ग्राउंड मालिक (Ground Owners):** अपने ग्राउंड लिस्ट करें, स्लॉट और कीमतें प्रबंधित करें और बुकिंग सत्यापित करें।
- **स्पोर्ट्स कोच (Sports Coaches):** व्यक्तिगत और समूह कोचिंग सत्र आयोजित करें, शेड्यूल बनाएं और खिलाड़ियों के प्रदर्शन का मूल्यांकन करें।
- **इवेंट आयोजक (Event Organizers):** टूर्नामेंट आयोजित करें, मैच फिक्सर बनाएं, टीमों का पंजीकरण करें और लाइव स्कोर दर्ज करें।
- **व्यवस्थापक (Administrators):** प्लेटफ़ॉर्म संचालन, केवाईसी सत्यापन, रिपोर्ट समीक्षा और नियमों का अनुपालन।

### 3. सटीक जानकारी और खाता सुरक्षा
3.1 आप पंजीकरण के दौरान सही, सटीक, वर्तमान और पूर्ण जानकारी प्रदान करने के लिए सहमत हैं।
3.2 आप अपने क्रेडेंशियल और OTP की गोपनीयता बनाए रखने के लिए पूरी तरह जिम्मेदार हैं।
3.3 भ्रामक जानकारी देने या गलत पहचान प्रस्तुत करने वाले खातों को निलंबित या समाप्त करने का अधिकार प्लेक्सेरा के पास सुरक्षित है।

### 4. बुकिंग, भुगतान और एस्क्रो सुविधा
4.1 प्लेक्सेरा स्वतंत्र सेवा प्रदाताओं (ग्राउंड मालिक, कोच, आयोजक) और उपयोगकर्ताओं के बीच खेल सेवाओं की सुविधा प्रदान करने वाले डिजिटल मध्यस्थ के रूप में कार्य करता है।
4.2 सभी शुल्क भारतीय रुपये (INR) में दर्शाए गए हैं। लागू कर (जैसे जीएसटी) और सुविधा शुल्क चेकआउट से पहले स्पष्ट रूप से दिखाए जाते हैं।
4.3 भुगतान भारतीय रिजर्व बैंक (RBI) द्वारा अधिकृत सुरक्षित पेमेंट गेटवे के माध्यम से संसाधित किए जाते हैं। प्लेक्सेरा आपके पूर्ण कार्ड विवरण संग्रहीत नहीं करता है।

### 5. रद्दीकरण और रिफंड नीति
5.1 रद्दीकरण और रिफंड प्लेक्सेरा की **रिफंड और रद्दीकरण नीति** के नियमों के अनुसार होंगे।
5.2 ग्राउंड बुकिंग रद्द करने के समय-आधारित नियम:
- स्लॉट से कम से कम 24 घंटे पहले: 100% पूरा रिफंड।
- स्लॉट से 12 से 24 घंटे पहले: 50% रिफंड (50% स्लॉट लॉक शुल्क कटेगा)।
- स्लॉट से 12 घंटे से कम समय में: 0% मानक रिफंड।
5.3 यदि ग्राउंड मालिक या आयोजक द्वारा कोई मैच या स्लॉट रद्द किया जाता है, तो उपयोगकर्ता को 100% पूरा रिफंड दिया जाएगा।

### 6. प्रतिबंधित आचरण
आप निम्नलिखित गतिविधियों में शामिल न होने के लिए सहमत हैं:
- धोखाधड़ी या फर्जी बुकिंग करना।
- अन्य उपयोगकर्ताओं, कोचों या ग्राउंड स्टाफ के साथ अभद्र व्यवहार, गाली-गलौज या उत्पीड़न करना।
- लाइव मैच स्कोर या टूर्नामेंट फिक्सर के साथ छेड़छाड़ करना।
- प्लेटफ़ॉर्म के एपीआई या सिस्टम का दुरुपयोग या रिवर्स इंजीनियरिंग करना।

### 7. बौद्धिक संपदा
प्लेक्सेरा के सभी लोगो, डिज़ाइन, कोड और स्कोरिंग एल्गोरिदम ऑपरेटर की अनन्य संपत्ति हैं। उपयोगकर्ता द्वारा अपलोड की गई सामग्री (टीम लोगो, फ़ोटो) उपयोगकर्ता की ही रहेगी, जिसके लिए उपयोगकर्ता प्लेक्सेरा को प्लेटफ़ॉर्म पर प्रदर्शित करने का लाइसेंस प्रदान करता है।

### 8. देयता की सीमा
8.1 खेल गतिविधियों में शारीरिक चोट का स्वाभाविक जोखिम होता है। उपयोगकर्ता अपने जोखिम पर खेलते हैं। खेल या प्रशिक्षण के दौरान लगने वाली आकस्मिक चोटों के लिए प्लेक्सेरा या वेन्यू पार्टनर उत्तरदायी नहीं होंगे।
8.2 लागू भारतीय कानून के तहत, किसी भी प्रत्यक्ष नुकसान के लिए प्लेक्सेरा की अधिकतम देयता उस प्रभावित बुकिंग के लिए प्लेक्सेरा द्वारा प्राप्त किए गए शुल्क तक ही सीमित होगी।

### 9. शासी कानून और विवाद समाधान
ये नियम भारत के कानूनों द्वारा शासित हैं। किसी भी विवाद का समाधान पहले 30 दिनों के भीतर आपसी सुलह से किया जाएगा, अन्यथा भारत के सक्षम न्यायालयों का विशेष क्षेत्राधिकार होगा।

### 10. शिकायत निवारण और संपर्क
किसी भी शिकायत या प्रश्न के लिए हमारे शिकायत अधिकारी से संपर्क करें:
- **ईमेल:** grievance@playxera.com
- **सपोर्ट:** support@playxera.com
- **पता:** प्लेक्सेरा स्पोर्ट्स प्लेटफ़ॉर्म, भारत
''';

      case 'PRIVACY_POLICY':
        return '''# प्लेक्सेरा गोपनीयता नीति

**प्रभावी तिथि:** 14 अक्टूबर, 2026
**संस्करण:** 1.0 (कानूनी और संचालन हेतु मान्य)

### 1. अवलोकन
प्लेक्सेरा आपकी गोपनीयता का पूरा सम्मान करता है। यह नीति स्पष्ट करती है कि सूचना प्रौद्योगिकी अधिनियम, 2000 और डिजिटल पर्सनल डेटा प्रोटेक्शन (DPDP) अधिनियम, 2023 के तहत आपकी जानकारी कैसे सुरक्षित रखी जाती है।

### 2. एकत्रित की जाने वाली जानकारी
हम केवल वही जानकारी एकत्र करते हैं जो खेल सेवाएं प्रदान करने के लिए आवश्यक है:
- **खाता एवं पहचान:** नाम, ईमेल, मोबाइल नंबर, उपयोगकर्ता भूमिका (खिलाड़ी, कोच, आयोजक, ग्राउंड मालिक)।
- **स्पोर्ट्स प्रोफाइल:** पसंदीदा खेल, पोजीशन, कौशल स्तर, मैच रिकॉर्ड और प्रोफ़ाइल चित्र।
- **बुकिंग और लेन-देन:** ग्राउंड आरक्षण, टूर्नामेंट प्रविष्टियां, कोचिंग सत्र, ऑर्डर आईडी और रिफंड इतिहास।
- **लोकेशन डेटा:** अनुमति मिलने पर, केवल नजदीकी खेल मैदान और अकादमियां दिखाने के लिए। ऐप बंद होने पर लोकेशन ट्रैक नहीं की जाती।

### 3. भुगतान डेटा सुरक्षा
प्लेक्सेरा कभी भी आपके डेबिट/क्रेडिट कार्ड नंबर, CVV या नेट बैंकिंग पासवर्ड संग्रहीत नहीं करता है। सभी भुगतान आरबीआई-अधिकृत और पीसीआई-डीएसएस प्रमाणित गेटवे द्वारा सुरक्षित होते हैं।

### 4. डेटा साझाकरण
हम आपकी व्यक्तिगत जानकारी किसी भी तीसरे पक्ष या विज्ञापन कंपनियों को नहीं बेचते हैं। बुकिंग पूर्ण करने के लिए केवल आवश्यक विवरण (खिलाड़ी का नाम, संपर्क) संबंधित ग्राउंड मालिक या कोच के साथ साझा किया जाता है।

### 5. उपयोगकर्ता अधिकार एवं डेटा विलोपन
आप किसी भी समय ऐप की प्रोफ़ाइल सेटिंग्स से या grievance@playxera.com पर ईमेल भेजकर अपना खाता और व्यक्तिगत डेटा पूरी तरह हटाने (Right to Erasure) का अनुरोध कर सकते हैं।
''';

      case 'REFUND_CANCELLATION':
        return '''# प्लेक्सेरा रिफंड और रद्दीकरण नीति

**प्रभावी तिथि:** 14 अक्टूबर, 2026
**संस्करण:** 1.0 (मानक और अनिवार्य)

### 1. ग्राउंड एवं सुविधा बुकिंग नियम
- **नियम A (100% पूरा रिफंड):** स्लॉट समय से कम से कम 24 घंटे पहले रद्द करने पर 100% पूर्ण रिफंड।
- **नियम B (50% रिफंड):** 12 से 24 घंटे के बीच रद्द करने पर 50% रिफंड, 50% वेन्यू लॉक शुल्क।
- **नियम C (0% मानक रिफंड):** 12 घंटे से कम समय में रद्द करने पर सामान्यतः 0% रिफंड। मेडिकल या आपात स्थिति में एडमिन समीक्षा उपलब्ध है।

### 2. आयोजक या ग्राउंड मालिक द्वारा रद्दीकरण
यदि ग्राउंड मालिक, आयोजक या प्लेटफ़ॉर्म द्वारा मौसम या रखरखाव के कारण बुकिंग रद्द की जाती है, तो ग्राहक को तुरंत 100% पूरा रिफंड दिया जाता है।

### 3. विफल भुगतान और समाधान
यदि बैंक से पैसा कट गया पर बुकिंग कन्फर्म नहीं हुई, तो सिस्टम 5-7 कार्य दिवसों में राशि स्वतः आपके खाते में वापस भेज देता है।
''';

      default:
        return fallback;
    }
  }
}
