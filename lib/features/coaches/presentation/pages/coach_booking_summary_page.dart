import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../../grounds/presentation/widgets/reservation_countdown_timer.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/widgets/top_up_and_pay_sheet.dart';
import '../../../payments/presentation/widgets/wallet_pin_dialog.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_pricing_plan.dart';
import '../providers/coach_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachBookingSummaryPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> bookingData;

  const CoachBookingSummaryPage({super.key, required this.bookingData});

  @override
  ConsumerState<CoachBookingSummaryPage> createState() =>
      _CoachBookingSummaryPageState();
}

class _CoachBookingSummaryPageState
    extends ConsumerState<CoachBookingSummaryPage> {
  bool _isProcessingPayment = false;

  @override
  Widget build(BuildContext context) {
    final coach = widget.bookingData['coach'] as Coach;
    final pricingPlan = widget.bookingData['pricingPlan'] as CoachPricingPlan;
    final date = widget.bookingData['date'] as String;
    final slot = widget.bookingData['slot'] as TimeSlot;
    final locationNotes = widget.bookingData['locationNotes'] as String?;

    final reservation = ref.watch(activeCoachSlotReservationProvider);

    final breakdown = CoachBookingPriceCalculator.calculateBreakdown(
      basePriceInPaise: pricingPlan.priceInPaise,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Booking Summary & Checkout')),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Active Temporary Reservation Banner
            if (reservation != null) ...[
              ReservationCountdownTimer(expiresAt: reservation.expiresAt),
              const SizedBox(height: AppSpacing.md),
            ],

            // Coach & Session Details Card
            Card(
              child: Padding(
                padding: AppSpacing.insetAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Coach Session Details'),
                        style: AppTypography.h3
                            .copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppSpacing.xs),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(coach.profileImage),
                      ),
                      title: Text(coach.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${coach.sports.join(', ').toUpperCase()} • ${pricingPlan.coachingType.displayName}'),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Date & Time:')),
                        Text(context.tr('{date} ({slot}.startTime - {slot2}.endTime)', {'date': '$date', 'slot': '$slot', 'slot2': '$slot'}),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (locationNotes != null &&
                        locationNotes.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Location Notes:')),
                          Expanded(
                            child: Text(
                              locationNotes,
                              textAlign: TextAlign.right,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Financial Fee Breakdown
            Card(
              child: Padding(
                padding: AppSpacing.insetAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Fee Breakdown'),
                        style: AppTypography.h3
                            .copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppSpacing.sm),
                    _buildPriceRow(
                        'Base Coaching Fee', breakdown.basePriceRupees),
                    _buildPriceRow(
                        'Platform Fee (2%)', breakdown.platformFeeRupees),
                    _buildPriceRow('Taxes (GST 18%)', breakdown.taxRupees),
                    const Divider(height: AppSpacing.md),
                    _buildPriceRow('Total Payable', breakdown.totalRupees,
                        isTotal: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Payment Method (Playxera Wallet)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('Payment Method'),
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded,
                          size: 14, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        context.tr('1-Tap Fast Pay'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final walletAsync = ref.watch(userWalletProvider);
                final totalRupees = breakdown.totalInPaise / 100.0;

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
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
                              context.tr('Playxera Wallet'),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            walletAsync.when(
                              data: (w) {
                                final hasEnough = w.balance >= totalRupees;
                                return Text(
                                  hasEnough
                                      ? context.tr('Available: ₹{toStringAsFixed} (Sufficient)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}'})
                                      : context.tr('Available: ₹{toStringAsFixed} (Need ₹{toStringAsFixed2} more)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}', 'toStringAsFixed2': '${(totalRupees - w.balance).toStringAsFixed(2)}'}),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: hasEnough
                                        ? AppColors.primaryGreen
                                        : AppColors.error,
                                  ),
                                );
                              },
                              loading: () => Text(
                                context.tr('Loading balance...'),
                                style: TextStyle(fontSize: 12),
                              ),
                              error: (_, __) => Text(
                                context.tr('Wallet available'),
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (walletAsync.asData != null &&
                          walletAsync.asData!.value.balance < totalRupees)
                        ElevatedButton.icon(
                          onPressed: () => context.push(AppRoutes.wallet),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 14),
                          label: Text(context.tr('Add Money'),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),

            // Pay & Confirm Button
            Consumer(
              builder: (_, ref, __) {
                final walletAsync = ref.watch(userWalletProvider);
                final totalRupees = breakdown.totalInPaise / 100.0;
                final currentWallet = walletAsync.asData?.value;
                final hasEnough = currentWallet != null &&
                    currentWallet.balance >= totalRupees;
                final shortfall = (currentWallet != null && !hasEnough)
                    ? totalRupees - currentWallet.balance
                    : 0.0;

                return SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (currentWallet != null && !hasEnough)
                          ? AppColors.primary.withAlpha(220)
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _isProcessingPayment
                        ? null
                        : () async {
                            if (reservation == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        context.tr('Reservation expired. Please reselect slot.'))),
                              );
                              return;
                            }

                            final pinOk = await WalletPinDialog.promptPinIfRequired(
                              context,
                              ref,
                              amount: totalRupees,
                              title: 'Authorize Coach Booking',
                              subtitle: 'Enter your 4-digit PIN to book session with ${coach.name}',
                            );
                            if (!pinOk) return;
                            if (!mounted) return;

                            final bookingRepo =
                                ref.read(coachBookingRepositoryProvider);

                            if (!context.mounted) return;
                            if (!hasEnough && currentWallet != null) {
                              await TopUpAndPaySheet.show(
                                context,
                                requiredAmount: totalRupees,
                                currentBalance: currentWallet.balance,
                                referenceId: reservation.id,
                                referenceType: 'COACH_BOOKING',
                                description:
                                    'Coach Booking - ${coach.name} (${pricingPlan.description})',
                                onSuccess: (paymentTransactionId) async {
                                  setState(() => _isProcessingPayment = true);
                                  try {
                                    await _finalizeCoachBooking(
                                      bookingRepo: bookingRepo,
                                      reservation: reservation,
                                      coach: coach,
                                      pricingPlan: pricingPlan,
                                      date: date,
                                      slot: slot,
                                      paymentTransactionId:
                                          paymentTransactionId,
                                      breakdown: breakdown,
                                      locationNotes: locationNotes,
                                    );
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(context.tr('Payment failed: {e}', {'e': '$e'})),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _isProcessingPayment = false);
                                    }
                                  }
                                },
                              );
                              return;
                            }

                            setState(() => _isProcessingPayment = true);

                            try {
                              // 1. Pay directly from wallet ledger
                              final walletTxn = await ref
                                  .read(walletActionsProvider)
                                  .payFromWallet(
                                    amount: totalRupees,
                                    referenceId: reservation.id,
                                    referenceType: 'COACH_BOOKING',
                                    description:
                                        'Coach Booking - ${coach.name} (${pricingPlan.description})',
                                  );

                              final paymentTransactionId = walletTxn[
                                          'transactionId']
                                      ?.toString() ??
                                  'txn_wallet_coach_${reservation.id}';
                              ref.invalidate(userWalletProvider);

                              await _finalizeCoachBooking(
                                bookingRepo: bookingRepo,
                                reservation: reservation,
                                coach: coach,
                                pricingPlan: pricingPlan,
                                date: date,
                                slot: slot,
                                paymentTransactionId: paymentTransactionId,
                                breakdown: breakdown,
                                locationNotes: locationNotes,
                              );
                            } catch (e) {
                              if (context.mounted) {
                                setState(() => _isProcessingPayment = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text(context.tr('Error completing payment: {e}', {'e': '$e'})),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
                          },
                    child: _isProcessingPayment
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                hasEnough
                                    ? Icons.account_balance_wallet_rounded
                                    : Icons.add_circle_outline_rounded,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                hasEnough
                                    ? context.tr('Pay {totalRupees} via Wallet & Confirm', {'totalRupees': '${breakdown.totalRupees}'})
                                    : context.tr('Add ₹{toStringAsFixed} to Wallet to Book', {'toStringAsFixed': '${shortfall.toStringAsFixed(2)}'}),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                fontSize: isTotal ? 16 : 14,
              )),
          Text(value,
              style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                fontSize: isTotal ? 16 : 14,
                color: isTotal ? AppColors.primary : null,
              )),
        ],
      ),
    );
  }

  Future<void> _finalizeCoachBooking({
    required dynamic bookingRepo,
    required dynamic reservation,
    required Coach coach,
    required CoachPricingPlan pricingPlan,
    required String date,
    required TimeSlot slot,
    required String paymentTransactionId,
    required CoachBookingPriceBreakdown breakdown,
    required String? locationNotes,
  }) async {
    final confirmedBooking = await bookingRepo.createCoachBooking(
      reservationId: reservation.id,
      userId: 'current_user',
      coachId: coach.id,
      coachName: coach.name,
      pricingPlanId: pricingPlan.id,
      coachingType: pricingPlan.coachingType,
      sportId: coach.sports.first,
      sportName: coach.sports.first.toUpperCase(),
      date: date,
      startTime: slot.startTime,
      endTime: slot.endTime,
      paymentId: paymentTransactionId,
      amountInPaise: breakdown.basePriceInPaise,
      platformFeeInPaise: breakdown.platformFeeInPaise,
      taxInPaise: breakdown.taxInPaise,
      totalAmountInPaise: breakdown.totalInPaise,
      locationNotes: locationNotes,
    );

    await ref
        .read(myCoachBookingsProvider.notifier)
        .addBooking(confirmedBooking);

    if (mounted) {
      context.go(
        '/coach/${coach.id}/book/confirmation',
        extra: confirmedBooking,
      );
    }
  }
}
