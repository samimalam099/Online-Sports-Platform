import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../providers/policies_providers.dart';

class PolicyDetailPage extends ConsumerStatefulWidget {
  final String policyType;

  const PolicyDetailPage({super.key, required this.policyType});

  @override
  ConsumerState<PolicyDetailPage> createState() => _PolicyDetailPageState();
}

class _PolicyDetailPageState extends ConsumerState<PolicyDetailPage> {
  bool _isHindiSelected = false;
  bool _isAccepting = false;

  @override
  Widget build(BuildContext context) {
    final policyAsync = ref.watch(policyDetailProvider(widget.policyType));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          _formatTitle(widget.policyType),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          policyAsync.when(
            data: (policy) {
              if (policy.contentHindi != null && policy.contentHindi!.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: Center(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        setState(() => _isHindiSelected = !_isHindiSelected);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.primary.withAlpha(50)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.translate_rounded, size: 14, color: AppColors.primary),
                            const SizedBox(width: 5),
                            Text(
                              _isHindiSelected ? 'English' : 'हिंदी',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: policyAsync.when(
        data: (policy) {
          final effectiveText =
              '${policy.effectiveDate.day.toString().padLeft(2, '0')}/${policy.effectiveDate.month.toString().padLeft(2, '0')}/${policy.effectiveDate.year}';
          final displayText = _isHindiSelected && policy.contentHindi != null
              ? policy.contentHindi!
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
                          'Effective: $effectiveText',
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
                              'Accepted',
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
                          'Mandatory',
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
                        _buildRefundScheduleMatrix(),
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
                              const Row(
                                children: [
                                  Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF1D4ED8)),
                                  SizedBox(width: 6),
                                  Text(
                                    'Executive Summary',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1D4ED8),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                policy.summary,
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
                              const Text(
                                'Platform Terms Agreement',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                'Consent required under Digital Personal Data & IT Act',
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
                          label: Text(_isAccepting ? 'Saving...' : 'Accept Policy'),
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
                                          content: Text('✅ ${policy.title} accepted successfully.'),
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
  Widget _buildRefundScheduleMatrix() {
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
              const Expanded(
                child: Text(
                  'Playxera Time-Based Refund Matrix',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Rule A: 100%
          _buildTierCard(
            rule: 'Rule A',
            condition: '≥ 24 Hours Notice',
            percentage: '100% Refund',
            desc: 'Customer receives full refund. Zero retention fee.',
            color: Colors.green,
            icon: Icons.check_circle_rounded,
          ),
          const SizedBox(height: 8),

          // Rule B: 50%
          _buildTierCard(
            rule: 'Rule B',
            condition: '12 to 24 Hours Notice',
            percentage: '50% Refund',
            desc: '50% refunded to user, 50% retained by ground/platform.',
            color: Colors.orange,
            icon: Icons.pie_chart_outline_rounded,
          ),
          const SizedBox(height: 8),

          // Rule C: 0%
          _buildTierCard(
            rule: 'Rule C',
            condition: '< 12 Hours Notice',
            percentage: '0% Standard Refund',
            desc: 'Late cancellation. Admin review available for medical/force majeure emergencies.',
            color: Colors.red,
            icon: Icons.cancel_outlined,
          ),
          const SizedBox(height: 8),

          // Rule D: Owner Cancel
          _buildTierCard(
            rule: 'Rule D',
            condition: 'Owner / Platform Cancel',
            percentage: '100% Full Refund',
            desc: 'Unconditional immediate refund if venue closes or cancels.',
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

  String _formatTitle(String rawType) {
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
}
