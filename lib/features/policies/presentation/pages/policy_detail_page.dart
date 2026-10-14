import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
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
      appBar: AppBar(
        title: Text(_formatTitle(widget.policyType)),
        actions: [
          policyAsync.when(
            data: (policy) {
              if (policy.contentHindi != null && policy.contentHindi!.isNotEmpty) {
                return TextButton.icon(
                  icon: const Icon(Icons.translate_rounded, size: 16),
                  label: Text(_isHindiSelected ? 'English' : 'हिंदी'),
                  onPressed: () {
                    setState(() => _isHindiSelected = !_isHindiSelected);
                  },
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
              '${policy.effectiveDate.day}/${policy.effectiveDate.month}/${policy.effectiveDate.year}';
          final displayText = _isHindiSelected && policy.contentHindi != null
              ? policy.contentHindi!
              : policy.content;

          return Column(
            children: [
              // Version & Metadata Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: Colors.grey.shade100,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Version ${policy.version} • Effective: $effectiveText',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (policy.hasAccepted)
                      const Row(
                        children: [
                          Icon(Icons.verified_rounded, size: 16, color: Colors.green),
                          SizedBox(width: 4),
                          Text('Accepted',
                              style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                        ],
                      ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Summary Box
                      if (policy.summary.isNotEmpty) ...[
                        Container(
                          padding: AppSpacing.insetAllMd,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primary.withAlpha(60)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Executive Summary',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                policy.summary,
                                style: const TextStyle(fontSize: 13, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],

                      // Full Policy Markdown / Text Display
                      Text(
                        displayText,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),

              // Bottom Explicit Acceptance Bar (if not accepted yet)
              if (!policy.hasAccepted)
                Container(
                  padding: AppSpacing.insetAllMd,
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
                              Text('Policy Consent', style: AppTypography.caption),
                              const Text(
                                'Required for active platform services',
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          icon: _isAccepting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Icons.check_rounded, size: 18),
                          label: Text(_isAccepting ? 'Recording...' : 'Accept Policy'),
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
                                          content: Text('Failed to record consent: $e'),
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: AppSpacing.insetAllLg,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                Text('Error loading policy: $err', textAlign: TextAlign.center),
                const SizedBox(height: 12),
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

  String _formatTitle(String rawType) {
    switch (rawType.toUpperCase()) {
      case 'TERMS_AND_CONDITIONS':
        return 'Terms & Conditions';
      case 'PRIVACY_POLICY':
        return 'Privacy Policy';
      case 'REFUND_CANCELLATION':
        return 'Refund & Cancellation';
      case 'BOOKING_POLICY':
        return 'Booking Policy';
      case 'GROUND_ACADEMY_POLICY':
        return 'Ground & Academy';
      case 'ORGANIZER_EVENT_POLICY':
        return 'Organizer & Event';
      case 'SPORTS_COACH_POLICY':
        return 'Sports Coach Policy';
      case 'PAYMENT_WALLET_POLICY':
        return 'Payment & Wallet';
      case 'COMMUNITY_GUIDELINES':
        return 'Community Guidelines';
      case 'MARKETPLACE_POLICY':
        return 'Marketplace Policy';
      case 'PLAYER_ACCOUNT_POLICY':
        return 'Player & Account';
      default:
        return 'Platform Policy';
    }
  }
}
