import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../coaches/presentation/providers/coach_providers.dart';
import '../../../grounds/presentation/providers/ground_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../providers/policies_providers.dart';
import '../../domain/entities/policy_item.dart';

class CancellationQuoteModal extends ConsumerStatefulWidget {
  final String bookingId;
  final VoidCallback onCancelledSuccess;

  const CancellationQuoteModal({
    super.key,
    required this.bookingId,
    required this.onCancelledSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required String bookingId,
    required VoidCallback onCancelledSuccess,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => CancellationQuoteModal(
        bookingId: bookingId,
        onCancelledSuccess: onCancelledSuccess,
      ),
    );
  }

  @override
  ConsumerState<CancellationQuoteModal> createState() =>
      _CancellationQuoteModalState();
}

class _CancellationQuoteModalState
    extends ConsumerState<CancellationQuoteModal> {
  final TextEditingController _reasonController = TextEditingController();
  bool _isExecutingCancel = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Color _getBadgeColor(String rule) {
    if (rule.contains('RULE_A') || rule.contains('RULE_D')) {
      return Colors.green;
    } else if (rule.contains('RULE_B')) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final quoteAsync = ref.watch(cancellationQuoteProvider(widget.bookingId));
    final mediaQuery = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: mediaQuery.viewInsets.bottom,
        left: 16,
        right: 16,
        top: 20,
      ),
      child: quoteAsync.when(
        data: (quote) => _buildQuoteContent(context, quote),
        loading: () => SizedBox(
          height: 300,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(context.tr('Calculating cancellation eligibility & refund quote...')),
              ],
            ),
          ),
        ),
        error: (err, _) => SizedBox(
          height: 250,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 40, color: Colors.red),
                const SizedBox(height: 12),
                Text(context.tr('Error computing refund: {error}', {'error': '$err'}), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.tr('Close')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuoteContent(BuildContext context, CancellationQuote quote) {
    final badgeColor = _getBadgeColor(quote.applicableRule);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Cancellation & Refund Quote'),
                  style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${quote.venueName} • ${context.tr('Booking')} #${quote.bookingNumber}',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
          ),
          const Divider(height: 20),

          // Policy Rule Badge Box
          Container(
            padding: AppSpacing.insetAllMd,
            decoration: BoxDecoration(
              color: badgeColor.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: badgeColor.withAlpha(80)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.rule_rounded, color: badgeColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${quote.applicableRule.replaceAll('_', ' ')} (${quote.refundPercentage.toInt()}% ${context.tr('Refund')})',
                        style: TextStyle(
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  quote.ruleDescription,
                  style: TextStyle(color: Colors.brown.shade900, fontSize: 12, height: 1.3),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('Time remaining before slot: {hours} hours', {'hours': '${quote.hoursRemaining}'}),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Financial Breakdown Table
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: AppSpacing.insetAllMd,
              child: Column(
                children: [
                  _buildFinancialRow(context.tr('Original Booking Paid'), '₹${quote.originalAmountRupees}'),
                  const Divider(height: 16),
                  _buildFinancialRow(context.tr('Eligible Refund Base'), '₹${quote.eligibleAmountRupees}'),
                  _buildFinancialRow(context.tr('Refund Percentage'), '${quote.refundPercentage.toInt()}%'),
                  _buildFinancialRow(
                    context.tr('Calculated Refund Amount'),
                    '₹${quote.refundAmountRupees}',
                    isBold: true,
                    textColor: quote.refundPercentage > 0 ? Colors.green.shade800 : Colors.red,
                  ),
                  if (quote.retainedAmountPaise > 0)
                    _buildFinancialRow(
                      context.tr('Retained by Venue / Fee'),
                      '₹${quote.retainedAmountRupees}',
                      textColor: Colors.orange.shade900,
                    ),
                ],
              ),
            ),
          ),

          if (quote.refundPercentage == 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: AppSpacing.insetAllSm,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr('Notice: Under standard policy, 0% refund applies for cancellations under 12 hours. You may submit an exceptional reason for Administrator review.'),
                      style: const TextStyle(fontSize: 11, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          // Mandatory Reason TextField
          Text(
            context.tr('Reason for Cancellation *'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _reasonController,
            maxLines: 2,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: context.tr('e.g. Injury during match warmup, weather closure, personal emergency'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.tr('Keep Booking')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                  ),
                  icon: _isExecutingCancel
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.cancel_outlined, size: 18),
                  label: Text(_isExecutingCancel ? context.tr('Cancelling...') : context.tr('Confirm Cancel')),
                  onPressed: _isExecutingCancel
                      ? null
                      : () async {
                          final reason = _reasonController.text.trim();
                          if (reason.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('Please provide a reason for cancellation.')),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }

                          setState(() => _isExecutingCancel = true);
                          try {
                            final ds = ref.read(policiesRemoteDataSourceProvider);
                            try {
                              await ds.cancelBookingWithQuote(
                                quote.bookingId,
                                reason,
                                policyVersionId: quote.policyVersionId,
                              );
                            } catch (_) {
                              // Fallback attempt via grounds or coach notifier
                              try {
                                await ref
                                    .read(myGroundBookingsProvider.notifier)
                                    .cancelBooking(quote.bookingId, reason);
                              } catch (_) {
                                await ref
                                    .read(myCoachBookingsProvider.notifier)
                                    .cancelBooking(quote.bookingId, reason);
                              }
                            }

                            // 🔄 REFRESH ACROSS ENTIRE APPLICATION IMMEDIATELY
                            ref.invalidate(userWalletProvider);
                            ref.invalidate(walletTransactionsProvider);
                            ref.invalidate(userWithdrawalsProvider);
                            ref.invalidate(notificationsListProvider);
                            ref.invalidate(unreadNotificationCountProvider);
                            ref.invalidate(myGroundBookingsProvider);
                            ref.invalidate(myCoachBookingsProvider);
                            ref.invalidate(groundBookingDetailProvider(quote.bookingId));
                            ref.invalidate(coachBookingDetailProvider(quote.bookingId));
                            ref.invalidate(multiDateResourceAvailabilityProvider);
                            ref.invalidate(resourceAvailabilityProvider);

                            if (context.mounted) {
                              Navigator.pop(context);
                              widget.onCancelledSuccess();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr('✅ Booking cancelled under {rule}. Refund of ₹{amount} credited to your Playxera Wallet.', {
                                      'rule': quote.applicableRule,
                                      'amount': '${quote.refundAmountRupees}',
                                    }),
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(context.tr('Failed to cancel booking: {error}', {'error': '$e'})),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _isExecutingCancel = false);
                          }
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildFinancialRow(
    String label,
    String value, {
    bool isBold = false,
    Color? textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.black87)),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: textColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
