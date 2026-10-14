import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../../academies/presentation/providers/booking_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../providers/ground_providers.dart';
import '../widgets/reservation_countdown_timer.dart';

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
  String _paymentMethod = 'WALLET'; // 'WALLET' or 'ONLINE'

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
        appBar: AppBar(title: const Text('Booking Summary')),
        body: const Center(
            child: Text('Invalid booking session. Please select slot again.')),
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

    final eqTotalPaise = selectedEquipments.fold(
        0, (sum, item) => sum + item.pricePerSessionInPaise) * datesCount;
    final breakdown = GroundBookingPriceCalculator.calculateBreakdown(
      baseSlotPriceInPaise: baseSlotPricePaise,
      equipmentFeeInPaise: eqTotalPaise,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Booking Summary'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_rounded),
            tooltip: 'Home',
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: venueAsync.when(
        data: (venue) {
          if (venue == null) {
            return const Center(child: Text('Venue not found'));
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
                      const SnackBar(
                          content: Text('Reservation expired! Slot released.')),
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
                                  child: Text('Dates: $datesText',
                                      style: AppTypography.bodySmall
                                          .copyWith(fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (dateSlotsMap.length > 1) ...[
                              Text('Schedule per Date:',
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
                                    Text(
                                        'Slot Time: $sStart – $sEnd ($dur ${dur == 1 ? "Hour" : "Hours"})',
                                        style: AppTypography.bodySmall
                                            .copyWith(fontWeight: FontWeight.w600)),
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
                                Text(
                                    'Playing Area: ${venue.groundAreaText}',
                                    style: AppTypography.bodySmall
                                        .copyWith(fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Equipment Rental Items (if any)
                      if (selectedEquipments.isNotEmpty) ...[
                        Text('Selected Equipment',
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
                            trailing: Text(price,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          );
                        }),
                        const Divider(height: AppSpacing.md),
                      ],

                      // Financial Fee Breakdown
                      Text('Fee Breakdown',
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.sm),
                      _buildRow(
                          'Base Slot Price', breakdown.baseSlotPriceRupees),
                      if (breakdown.equipmentFeeInPaise > 0)
                        _buildRow(
                            'Equipment Rental', breakdown.equipmentFeeRupees),
                      _buildRow('Subtotal', breakdown.subtotalRupees),
                      _buildRow(
                          'Platform Fee (2%)', breakdown.platformFeeRupees),
                      _buildRow('GST Tax (18%)', breakdown.taxRupees),
                      const Divider(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Payable',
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
                                  'Cancellation & Refund Policy',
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
                                'Read full Refund Policy & Legal Terms →',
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
                            Text(
                              'Payment Method',
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Wallet option
                            InkWell(
                              onTap: () => setState(() => _paymentMethod = 'WALLET'),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _paymentMethod == 'WALLET'
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: _paymentMethod == 'WALLET' ? 2 : 1,
                                  ),
                                  color: _paymentMethod == 'WALLET'
                                      ? AppColors.primary.withAlpha(12)
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    Radio<String>(
                                      value: 'WALLET',
                                      groupValue: _paymentMethod,
                                      onChanged: (val) =>
                                          setState(() => _paymentMethod = val!),
                                      activeColor: AppColors.primary,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.account_balance_wallet_rounded,
                                      color: AppColors.primary,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Playxera Wallet (1-Tap Fast Pay)',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13),
                                          ),
                                          const SizedBox(height: 2),
                                          walletAsync.when(
                                            data: (w) {
                                              final hasEnough =
                                                  w.balance >= totalRupees;
                                              return Text(
                                                hasEnough
                                                    ? 'Available: ₹${w.balance.toStringAsFixed(2)} (Sufficient)'
                                                    : 'Available: ₹${w.balance.toStringAsFixed(2)} (Need ₹${(totalRupees - w.balance).toStringAsFixed(2)} more)',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: hasEnough
                                                      ? AppColors.primaryGreen
                                                      : AppColors.error,
                                                ),
                                              );
                                            },
                                            loading: () => const Text(
                                              'Checking wallet balance...',
                                              style: TextStyle(fontSize: 11),
                                            ),
                                            error: (_, __) => const Text(
                                              'Wallet available',
                                              style: TextStyle(fontSize: 11),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (walletAsync.asData != null &&
                                        walletAsync.asData!.value.balance <
                                            totalRupees)
                                      TextButton(
                                        onPressed: () =>
                                            context.push(AppRoutes.wallet),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        child: const Text('Add Money',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12)),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Online Payment option
                            InkWell(
                              onTap: () => setState(() => _paymentMethod = 'ONLINE'),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _paymentMethod == 'ONLINE'
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: _paymentMethod == 'ONLINE' ? 2 : 1,
                                  ),
                                  color: _paymentMethod == 'ONLINE'
                                      ? AppColors.primary.withAlpha(12)
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    Radio<String>(
                                      value: 'ONLINE',
                                      groupValue: _paymentMethod,
                                      onChanged: (val) =>
                                          setState(() => _paymentMethod = val!),
                                      activeColor: AppColors.primary,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.payment_rounded,
                                      color: AppColors.secondary,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Online Payment (UPI, Cards, NetBanking)',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            'Razorpay secure gateway checkout',
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
                            'I have read and agree to the Playxera Terms & Conditions, Ground Booking Policy, and Refund Policy.',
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
                                const SnackBar(
                                  content: Text('Please log in to complete your booking.'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              context.push(AppRoutes.login);
                              return;
                            }

                            setState(() => _isProcessingPayment = true);
                            try {
                              final bookingRepo =
                                  ref.read(groundBookingRepositoryProvider);

                              String paymentTransactionId;

                              if (_paymentMethod == 'WALLET') {
                                final currentWallet = walletAsync.asData?.value;
                                if (currentWallet != null && currentWallet.balance < totalRupees) {
                                  final shortfall = totalRupees - currentWallet.balance;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Insufficient wallet balance (₹${currentWallet.balance.toStringAsFixed(2)}). Need ₹${shortfall.toStringAsFixed(2)} more. Please add money.',
                                      ),
                                      backgroundColor: AppColors.error,
                                      action: SnackBarAction(
                                        label: 'Add Money',
                                        textColor: Colors.white,
                                        onPressed: () => context.push(AppRoutes.wallet),
                                      ),
                                    ),
                                  );
                                  setState(() => _isProcessingPayment = false);
                                  return;
                                }

                                // Pay directly from wallet ledger
                                final walletTxn = await ref.read(walletActionsProvider).payFromWallet(
                                  amount: totalRupees,
                                  referenceId: reservation.id,
                                  referenceType: 'GROUND_BOOKING',
                                  description: 'Ground Booking - ${venue.name} (${resource.name})',
                                );
                                paymentTransactionId = walletTxn['transactionId']?.toString() ?? 'txn_wallet_${reservation.id}';
                              } else {
                                // Online Payment via Gateway
                                final paymentRepo =
                                    ref.read(paymentRepositoryProvider);
                                final orderResult =
                                    await paymentRepo.createPaymentOrder(
                                  bookingId: reservation.id,
                                  amountInPaise: breakdown.totalInPaise,
                                  idempotencyKey: 'idem_${reservation.id}',
                                );
                                final order = orderResult.dataOrNull;
                                if (order == null) {
                                  throw Exception(
                                      'Failed to create payment order');
                                }

                                final verifyResult =
                                    await paymentRepo.verifyPayment(
                                  orderId: order.orderId,
                                  transactionId:
                                      'txn_mock_${DateTime.now().millisecondsSinceEpoch}',
                                );
                                final verifiedOrder = verifyResult.dataOrNull;
                                if (verifiedOrder == null) {
                                  throw Exception('Payment verification failed');
                                }
                                paymentTransactionId = verifiedOrder.id;
                              }

                              // Build per-date slots payload for multi-date per-slot booking
                              final dateSlotsPayload = <Map<String, String>>[];
                              final activeDatesSet = selectedDates.isNotEmpty
                                  ? selectedDates.toSet()
                                  : {date};
                              if (dateSlotsMap.isNotEmpty) {
                                for (final entry in dateSlotsMap.entries) {
                                  if (activeDatesSet.contains(entry.key) &&
                                      entry.value.isNotEmpty) {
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

                              // 3. Confirm Ground Booking
                              final confirmedBookings =
                                  await bookingRepo.createBooking(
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
                                platformFeeInPaise:
                                    breakdown.platformFeeInPaise,
                                taxInPaise: breakdown.taxInPaise,
                                totalAmountInPaise: breakdown.totalInPaise,
                                selectedEquipments: selectedEquipments,
                                selectedDates: selectedDates,
                                dateSlots: dateSlotsPayload,
                              );

                              ref.invalidate(myGroundBookingsProvider);
                              ref.invalidate(multiDateResourceAvailabilityProvider);
                              ref.invalidate(resourceAvailabilityProvider);

                              if (context.mounted) {
                                context.go(
                                    '/ground/${venue.id}/book/confirmation',
                                    extra: confirmedBookings.first);
                              }
                            } catch (e) {
                              if (context.mounted) {
                                if (e is UnauthorizedError ||
                                    (e is AppException && e.statusCode == 401) ||
                                    e.toString().contains('401') ||
                                    e.toString().contains('Unauthorized')) {
                                  await ref
                                      .read(authNotifierProvider.notifier)
                                      .signOut();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Session expired. Please sign in to confirm your booking.'),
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
                            } finally {
                              if (mounted) {
                                setState(() => _isProcessingPayment = false);
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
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
                        : Text('Pay ${breakdown.totalRupees} & Confirm',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, __) => Center(child: Text('Error: $err')),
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
}
