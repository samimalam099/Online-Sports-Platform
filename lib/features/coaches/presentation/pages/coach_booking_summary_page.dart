import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../../grounds/presentation/widgets/reservation_countdown_timer.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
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
                        Text(
                            context.tr('{date} ({startTime} - {endTime})', {
                              'date': date,
                              'startTime': slot.startTime,
                              'endTime': slot.endTime,
                            }),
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

            // Online coach booking payment guard banner
            Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: AppColors.error.withAlpha(16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withAlpha(80)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.error, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr(
                          'Online coach booking payments are temporarily unavailable. Your wallet will not be charged.'),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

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
                    onPressed: () {
                      final currentUser = ref.read(currentUserProvider);
                      if (currentUser == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.tr(
                                'Please log in to complete your booking.')),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        context.push(AppRoutes.login);
                        return;
                      }

                      if (reservation == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  context.tr('Reservation expired. Please reselect slot.'))),
                        );
                        return;
                      }

                      // Guard: backend /coaches/:id/bookings returns 503 until
                      // a verified coach payment flow exists. Never debit wallet
                      // before a confirmed booking path is available.
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(context.tr(
                              'Coach bookings are temporarily unavailable until verified payment is configured.')),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          hasEnough
                              ? Icons.info_outline_rounded
                              : Icons.info_outline_rounded,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasEnough
                              ? context.tr('Booking Unavailable ({totalRupees})', {'totalRupees': breakdown.totalRupees})
                              : context.tr('Booking Unavailable (Shortfall ₹{toStringAsFixed})', {'toStringAsFixed': shortfall.toStringAsFixed(2)}),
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
}
