import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/widgets/top_up_and_pay_sheet.dart';
import '../../../payments/presentation/widgets/wallet_pin_dialog.dart';
import '../providers/ground_providers.dart';
import '../widgets/reservation_countdown_timer.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../partner_dashboards/presentation/providers/business_owner_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class GroundBookingSummaryPage extends ConsumerStatefulWidget {
  final String groundId;

  const GroundBookingSummaryPage({super.key, required this.groundId});

  @override
  ConsumerState<GroundBookingSummaryPage> createState() =>
      _GroundBookingSummaryPageState();
}

class _GroundBookingSummaryPageState
    extends ConsumerState<GroundBookingSummaryPage> {
  bool _isProcessingPayment = false;
  bool _hasAcceptedPolicy = false;

  @override
  Widget build(BuildContext context) {
    final venueAsync = ref.watch(venueDetailsProvider(widget.groundId));
    final resource = ref.watch(selectedResourceProvider);
    final date = ref.watch(selectedBookingDateProvider);
    final selectedDates = ref.watch(selectedBookingDatesProvider);
    final dateSlotsMap = ref.watch(selectedDateSlotsMapProvider);
    final datesCount = selectedDates.isNotEmpty ? selectedDates.length : 1;
    final datesText = selectedDates.length > 1
        ? '${selectedDates.length} Dates (${selectedDates.join(', ')})'
        : date;
    final slot = ref.watch(selectedTimeSlotProvider);
    final reservation = ref.watch(activeSlotReservationProvider);
    final selectedEquipments = ref.watch(selectedEquipmentsProvider);

    if (resource == null || slot == null || reservation == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Booking Summary'))),
        body: Center(
            child: Text(context.tr('Invalid booking session. Please select slot again.'))),
      );
    }

    int baseSlotPricePaise = 0;
    final datesList = selectedDates.isNotEmpty ? selectedDates : [date];
    if (dateSlotsMap.isNotEmpty) {
      for (final d in datesList) {
        final dSlots = dateSlotsMap[d];
        if (dSlots != null && dSlots.isNotEmpty) {
          baseSlotPricePaise += dSlots.fold(0, (sum, s) => sum + s.priceInPaise);
        } else {
          baseSlotPricePaise += slot.priceInPaise;
        }
      }
    } else {
      baseSlotPricePaise = slot.priceInPaise * datesCount;
    }

    // Always prefer the server-calculated reservation.totalAmountPaise so the
    // displayed Total Payable and wallet payment match backend validation
    // (including multi-hour duration, weekend, and peak-hour pricing).
    if (reservation.totalAmountPaise != null && reservation.totalAmountPaise! > 0) {
      baseSlotPricePaise = reservation.totalAmountPaise!;
    }

    // Backend /grounds/:id/bookings prices slots only; equipment rentals are
    // not billed online by the server, so keep client total aligned to prevent
    // wallet overcharges and refund mismatches.
    final breakdown = GroundBookingPriceCalculator.calculateBreakdown(
      baseSlotPriceInPaise: baseSlotPricePaise,
      equipmentFeeInPaise: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Review Booking Summary')),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_rounded),
            tooltip: context.tr('Home'),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: venueAsync.when(
        data: (venue) {
          if (venue == null) {
            return Center(child: Text(context.tr('Venue not found')));
          }

          final walletAsync = ref.watch(userWalletProvider);
          final totalRupees = breakdown.totalInPaise / 100.0;

          return Padding(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Active Reservation Countdown Timer
                ReservationCountdownTimer(
                  expiresAt: reservation.expiresAt,
                  onExpired: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(context.tr('Reservation expired! Slot released.'))),
                    );
                    context.pop();
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                Expanded(
                  child: ListView(
                    children: [
                      // Venue & Slot Summary Card
                      Container(
                        padding: AppSpacing.insetAllMd,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(venue.name,
                                style: AppTypography.h2
                                    .copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              '${resource.name} • ${resource.sportId.toUpperCase()}',
                              style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold),
                            ),
                            const Divider(height: AppSpacing.md),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.calendar_today,
                                    size: 16, color: AppColors.textSecondary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(context.tr('Dates: {datesText}', {'datesText': '$datesText'}),
                                      style: AppTypography.bodySmall
                                          .copyWith(fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (dateSlotsMap.length > 1) ...[
                              Text(context.tr('Schedule per Date:'),
                                  style: AppTypography.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.bold)),
                              ...dateSlotsMap.entries.map((entry) {
                                final sText = entry.value.isNotEmpty
                                    ? '${entry.value.first.startTime} – ${entry.value.last.endTime}'
                                    : '${slot.startTime} – ${slot.endTime}';
                                return Padding(
                                  padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                                  child: Text('${entry.key}: $sText',
                                      style: AppTypography.bodySmall.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary)),
                                );
                              }),
                            ] else ...[
                              Builder(builder: (context) {
                                final dSlots = dateSlotsMap[date];
                                final sStart = (dSlots != null && dSlots.isNotEmpty)
                                    ? dSlots.first.startTime
                                    : slot.startTime;
                                final sEnd = (dSlots != null && dSlots.isNotEmpty)
                                    ? dSlots.last.endTime
                                    : slot.endTime;
                                final dur = (dSlots != null && dSlots.isNotEmpty)
                                    ? dSlots.length
                                    : 1;
                                return Row(
                                  children: [
                                    const Icon(Icons.access_time,
                                        size: 16, color: AppColors.textSecondary),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Slot Time: $sStart – $sEnd ($dur ${dur == 1 ? "Hour" : "Hours"})',
                                        style: AppTypography.bodySmall
                                            .copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            ],
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.aspect_ratio_rounded,
                                    size: 16, color: AppColors.textSecondary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    context.tr('Playing Area: {groundAreaText}', {'groundAreaText': '${venue.groundAreaText}'}),
                                    style: AppTypography.bodySmall
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Equipment Rental Items (if any)
                      if (selectedEquipments.isNotEmpty) ...[
                        Text(context.tr('Selected Equipment (Pay at Venue)'),
                            style: AppTypography.h3
                                .copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: AppSpacing.xs),
                        ...selectedEquipments.map((eq) {
                          final price =
                              GroundBookingPriceCalculator.formatPaiseToRupees(
                                  eq.pricePerSessionInPaise);
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(eq.name),
                            trailing: Text('$price (${context.tr('at venue')})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          );
                        }),
                        const Divider(height: AppSpacing.md),
                      ],

                      // Financial Fee Breakdown
                      Text(context.tr('Fee Breakdown'),
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.sm),
                      _buildRow(
                          'Base Slot Price', breakdown.baseSlotPriceRupees),
                      if (breakdown.equipmentFeeInPaise > 0)
                        _buildRow(
                            'Equipment Rental', breakdown.equipmentFeeRupees),
                      _buildRow('Subtotal', breakdown.subtotalRupees),
                      const Divider(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Total Payable'),
                              style: AppTypography.h2
                                  .copyWith(fontWeight: FontWeight.bold)),
                          Text(
                            breakdown.totalRupees,
                            style: AppTypography.h1.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Legal & Cancellation Policy Disclosure Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withAlpha(60),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.shield_outlined,
                                    size: 18, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  context.tr('Cancellation & Refund Policy'),
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _buildPolicyBullet(
                              '≥ 24 hours prior to slot:',
                              '100% full refund',
                              AppColors.primaryGreen,
                            ),
                            _buildPolicyBullet(
                              '12 to 24 hours prior to slot:',
                              '50% refund (50% retained)',
                              Colors.orange,
                            ),
                            _buildPolicyBullet(
                              '< 12 hours prior to slot:',
                              'Non-refundable (0%)',
                              AppColors.error,
                            ),
                            _buildPolicyBullet(
                              'Ground owner/unforeseen cancellation:',
                              '100% full refund',
                              AppColors.primaryGreen,
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => context.push('/policies/REFUND_CANCELLATION'),
                              child: Text(
                                context.tr('Read full Refund Policy & Legal Terms →'),
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Payment Method Selector
                      Container(
                        padding: AppSpacing.insetAllMd,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context.tr('Payment Method'),
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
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
                            // Playxera Wallet card
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                                color: AppColors.primary.withAlpha(12),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          context.tr('Playxera Wallet'),
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14),
                                        ),
                                        const SizedBox(height: 2),
                                        walletAsync.when(
                                          data: (w) {
                                            final hasEnough =
                                                w.balance >= totalRupees;
                                            return Text(
                                              hasEnough
                                                  ? context.tr('Available: ₹{toStringAsFixed} (Sufficient)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}'})
                                                  : context.tr('Available: ₹{toStringAsFixed} (Need ₹{toStringAsFixed2} more)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}', 'toStringAsFixed2': '${(totalRupees - w.balance).toStringAsFixed(2)}'}),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: hasEnough
                                                    ? AppColors.primaryGreen
                                                    : AppColors.error,
                                              ),
                                            );
                                          },
                                          loading: () => Text(
                                            context.tr('Checking wallet balance...'),
                                            style: TextStyle(fontSize: 11),
                                          ),
                                          error: (_, __) => Text(
                                            context.tr('Wallet available'),
                                            style: TextStyle(fontSize: 11),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (walletAsync.asData != null &&
                                      walletAsync.asData!.value.balance <
                                          totalRupees)
                                    ElevatedButton.icon(
                                      onPressed: () =>
                                          context.push(AppRoutes.wallet),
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
                                      icon: const Icon(Icons.add_rounded,
                                          size: 14),
                                      label: Text(context.tr('Add Money'),
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11)),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Mandatory Explicit Unselected Policy Checkbox
                      Container(
                        decoration: BoxDecoration(
                          color: _hasAcceptedPolicy
                              ? AppColors.primary.withAlpha(15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _hasAcceptedPolicy
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: CheckboxListTile(
                          value: _hasAcceptedPolicy,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 0),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: AppColors.primary,
                          title: Text(
                            context.tr('I have read and agree to the Playxera Terms & Conditions, Ground Booking Policy, and Refund Policy.'),
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          onChanged: (val) {
                            setState(() => _hasAcceptedPolicy = val ?? false);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                // Pay Now Button (Disabled until policy is explicitly accepted)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (!_hasAcceptedPolicy || _isProcessingPayment)
                        ? null
                        : () async {
                            final currentUser = ref.read(currentUserProvider);
                            if (currentUser == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(context.tr('Please log in to complete your booking.')),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              context.push(AppRoutes.login);
                              return;
                            }

                            final pinOk = await WalletPinDialog.promptPinIfRequired(
                              context,
                              ref,
                              amount: totalRupees,
                              title: 'Authorize Ground Booking',
                              subtitle: 'Enter your 4-digit PIN to pay for ${venue.name}',
                            );
                            if (!pinOk) {
                              return;
                            }
                            if (!mounted) return;

                            setState(() => _isProcessingPayment = true);
                            try {
                              final bookingRepo =
                                  ref.read(groundBookingRepositoryProvider);

                              final currentWallet = walletAsync.hasValue
                                  ? walletAsync.requireValue
                                  : await ref.read(userWalletProvider.future);
                              if (!context.mounted) return;
                              if (currentWallet.balance < totalRupees) {
                                setState(() => _isProcessingPayment = false);
                                await TopUpAndPaySheet.show(
                                  context,
                                  requiredAmount: totalRupees,
                                  currentBalance: currentWallet.balance,
                                  referenceId: reservation.id,
                                  referenceType: 'GROUND_BOOKING',
                                  description:
                                      'Ground Booking - ${venue.name} (${resource.name})',
                                  onSuccess: (paymentTransactionId) async {
                                    setState(() => _isProcessingPayment = true);
                                    try {
                                      await _finalizeGroundBooking(
                                        bookingRepo: bookingRepo,
                                        reservation: reservation,
                                        currentUser: currentUser,
                                        venue: venue,
                                        resource: resource,
                                        date: date,
                                        slot: slot,
                                        paymentTransactionId: paymentTransactionId,
                                        breakdown: breakdown,
                                        selectedEquipments: selectedEquipments,
                                        selectedDates: selectedDates,
                                        dateSlotsMap: dateSlotsMap,
                                      );
                                    } catch (e) {
                                      if (mounted) _handleBookingError(e);
                                    } finally {
                                      if (mounted) {
                                        setState(() => _isProcessingPayment = false);
                                      }
                                    }
                                  },
                                );
                                return;
                              }

                              // Pay directly from wallet ledger
                              final walletTxn = await ref
                                  .read(walletActionsProvider)
                                  .payFromWallet(
                                    amount: totalRupees,
                                    referenceId: reservation.id,
                                    referenceType: 'GROUND_BOOKING',
                                    description:
                                        'Ground Booking - ${venue.name} (${resource.name})',
                                  );
                              final paymentTransactionId =
                                  walletTxn['transactionId']?.toString() ??
                                      'txn_wallet_${reservation.id}';
                              ref.invalidate(userWalletProvider);

                              await _finalizeGroundBooking(
                                bookingRepo: bookingRepo,
                                reservation: reservation,
                                currentUser: currentUser,
                                venue: venue,
                                resource: resource,
                                date: date,
                                slot: slot,
                                paymentTransactionId: paymentTransactionId,
                                breakdown: breakdown,
                                selectedEquipments: selectedEquipments,
                                selectedDates: selectedDates,
                                dateSlotsMap: dateSlotsMap,
                              );
                            } catch (e) {
                              if (context.mounted) {
                                _handleBookingError(e);
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _isProcessingPayment = false);
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (walletAsync.asData != null &&
                              walletAsync.asData!.value.balance < totalRupees)
                          ? AppColors.primary.withAlpha(220)
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isProcessingPayment
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Builder(
                            builder: (context) {
                              final currentWallet = walletAsync.asData?.value;
                              final hasEnough = currentWallet != null &&
                                  currentWallet.balance >= totalRupees;
                              final shortfall = (currentWallet != null && !hasEnough)
                                  ? totalRupees - currentWallet.balance
                                  : 0.0;

                              return Row(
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
                                        ? context.tr('Pay {totalRupees} via Wallet', {'totalRupees': '${breakdown.totalRupees}'})
                                        : context.tr('Add ₹{toStringAsFixed} to Wallet to Pay', {'toStringAsFixed': '${shortfall.toStringAsFixed(2)}'}),
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, __) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.textSecondary)),
          Text(value,
              style: AppTypography.bodySmall
                  .copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildPolicyBullet(String timeFrame, String refundRule, Color ruleColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6, right: 6),
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: ruleColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                ),
                children: [
                  TextSpan(
                    text: '$timeFrame ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: refundRule,
                    style: TextStyle(
                      color: ruleColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleBookingError(Object e) async {
    if (!mounted) return;
    if (e is UnauthorizedError ||
        (e is AppException && e.statusCode == 401) ||
        e.toString().contains('401') ||
        e.toString().contains('Unauthorized')) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Session expired. Please sign in to confirm your booking.')),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.push(AppRoutes.login);
      }
      return;
    }

    final message = e is AppException
        ? e.message
        : e.toString().replaceFirst('Exception: ', '');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _finalizeGroundBooking({
    required dynamic bookingRepo,
    required dynamic reservation,
    required dynamic currentUser,
    required dynamic venue,
    required dynamic resource,
    required String date,
    required dynamic slot,
    required String paymentTransactionId,
    required dynamic breakdown,
    required List<dynamic> selectedEquipments,
    required List<String> selectedDates,
    required Map<String, List<dynamic>> dateSlotsMap,
  }) async {
    final dateSlotsPayload = <Map<String, String>>[];
    final activeDatesSet = selectedDates.isNotEmpty ? selectedDates.toSet() : {date};
    if (dateSlotsMap.isNotEmpty) {
      for (final entry in dateSlotsMap.entries) {
        if (activeDatesSet.contains(entry.key) && entry.value.isNotEmpty) {
          dateSlotsPayload.add({
            'bookingDate': entry.key,
            'startTime': entry.value.first.startTime,
            'endTime': entry.value.last.endTime,
          });
        }
      }
    }

    final effectiveStartTime = (dateSlotsMap[date]?.isNotEmpty == true)
        ? dateSlotsMap[date]!.first.startTime
        : slot.startTime;
    final effectiveEndTime = (dateSlotsMap[date]?.isNotEmpty == true)
        ? dateSlotsMap[date]!.last.endTime
        : slot.endTime;

    final confirmedBookings = await bookingRepo.createBooking(
      reservationId: reservation.id,
      userId: currentUser.id,
      venueId: venue.id,
      venueName: venue.name,
      resourceId: resource.id,
      resourceName: resource.name,
      sportId: resource.sportId,
      sportName: resource.sportId.toUpperCase(),
      date: date,
      startTime: effectiveStartTime,
      endTime: effectiveEndTime,
      paymentId: paymentTransactionId,
      amountInPaise: breakdown.baseSlotPriceInPaise,
      platformFeeInPaise: breakdown.platformFeeInPaise,
      taxInPaise: breakdown.taxInPaise,
      totalAmountInPaise: breakdown.totalInPaise,
      selectedEquipments: selectedEquipments,
      selectedDates: selectedDates,
      dateSlots: dateSlotsPayload,
    );

    ref.invalidate(myGroundBookingsProvider);
    ref.invalidate(multiDateResourceAvailabilityProvider);
    ref.invalidate(resourceAvailabilityProvider);
    ref.invalidate(userWalletProvider);
    ref.invalidate(unreadNotificationCountProvider);
    ref.invalidate(notificationsListProvider);
    ref.invalidate(myGroundsNotifierProvider);

    if (mounted) {
      context.go(
        '/ground/${venue.id}/book/confirmation',
        extra: confirmedBookings.first,
      );
    }
  }
}
