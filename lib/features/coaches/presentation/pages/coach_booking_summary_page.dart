import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../../academies/presentation/providers/booking_providers.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../../grounds/presentation/widgets/reservation_countdown_timer.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_pricing_plan.dart';
import '../providers/coach_providers.dart';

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
        title: const Text('Booking Summary & Checkout'),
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
                    Text('Coach Session Details',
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
                        const Text('Date & Time:'),
                        Text('$date ($slot.startTime - $slot.endTime)',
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
                          const Text('Location Notes:'),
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
                    Text('Fee Breakdown',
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
            const SizedBox(height: AppSpacing.xl),

            // Pay & Confirm Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isProcessingPayment
                    ? null
                    : () async {
                        if (reservation == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Reservation expired. Please reselect slot.')),
                          );
                          return;
                        }

                        setState(() => _isProcessingPayment = true);

                        try {
                          final paymentRepo =
                              ref.read(paymentRepositoryProvider);
                          final bookingRepo =
                              ref.read(coachBookingRepositoryProvider);

                          // 1. Create Payment Order
                          final orderResult =
                              await paymentRepo.createPaymentOrder(
                            bookingId: reservation.id,
                            amountInPaise: breakdown.totalInPaise,
                            idempotencyKey: 'idem_${reservation.id}',
                          );
                          final order = orderResult.dataOrNull;
                          if (order == null) {
                            throw Exception('Failed to create payment order');
                          }

                          // 2. Mock payment verification
                          final verifyResult = await paymentRepo.verifyPayment(
                            orderId: order.orderId,
                            transactionId:
                                'txn_mock_${DateTime.now().millisecondsSinceEpoch}',
                          );
                          final verifiedOrder = verifyResult.dataOrNull;

                          if (verifiedOrder == null) {
                            throw Exception('Payment verification failed');
                          }

                          // 3. Confirm Coach Booking
                          final confirmedBooking =
                              await bookingRepo.createCoachBooking(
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
                            paymentId: verifiedOrder.id,
                            amountInPaise: breakdown.basePriceInPaise,
                            platformFeeInPaise: breakdown.platformFeeInPaise,
                            taxInPaise: breakdown.taxInPaise,
                            totalAmountInPaise: breakdown.totalInPaise,
                            locationNotes: locationNotes,
                          );

                          // Add to my coach bookings provider state
                          await ref
                              .read(myCoachBookingsProvider.notifier)
                              .addBooking(confirmedBooking);

                          if (mounted) {
                            context.go('/coach/${coach.id}/book/confirmation',
                                extra: confirmedBooking);
                          }
                        } catch (e) {
                          if (mounted) {
                            setState(() => _isProcessingPayment = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error completing payment: $e'),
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
                    : Text('Pay ${breakdown.totalRupees} & Confirm',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
              ),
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
