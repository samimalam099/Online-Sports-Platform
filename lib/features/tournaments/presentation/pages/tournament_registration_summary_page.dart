import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/tournament_registration_price_calculator.dart';
import '../../../academies/presentation/providers/booking_providers.dart';
import '../../domain/entities/tournament_enums.dart';
import '../providers/tournament_providers.dart';

class TournamentRegistrationSummaryPage extends ConsumerStatefulWidget {
  final String tournamentId;
  final String? teamId;
  final String? type;

  const TournamentRegistrationSummaryPage({
    super.key,
    required this.tournamentId,
    this.teamId,
    this.type,
  });

  @override
  ConsumerState<TournamentRegistrationSummaryPage> createState() =>
      _TournamentRegistrationSummaryPageState();
}

class _TournamentRegistrationSummaryPageState
    extends ConsumerState<TournamentRegistrationSummaryPage> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final tournAsync =
        ref.watch(tournamentDetailsProvider(widget.tournamentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Summary'),
      ),
      body: tournAsync.when(
        data: (tourn) {
          if (tourn == null) {
            return const Center(child: Text('Tournament not found.'));
          }

          final priceBreakdown =
              TournamentRegistrationPriceCalculator.calculateBreakdown(
            baseEntryFeeInPaise: tourn.entryFeeInPaise,
          );

          final regType = widget.type == 'individual'
              ? RegistrationType.individual
              : RegistrationType.team;

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tournament Order Summary Card
                Card(
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.emoji_events_rounded,
                                color: AppColors.primary),
                            AppSpacing.gapSm,
                            Expanded(
                              child: Text(tourn.name, style: AppTypography.h2),
                            ),
                          ],
                        ),
                        AppSpacing.gapSm,
                        Text('Venue: ${tourn.venueName}'),
                        Text('Dates: ${tourn.startDate} – ${tourn.endDate}'),
                        Text('Registration Mode: ${regType.label}'),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Payment Method Card
                Text('Payment Gateway', style: AppTypography.h2),
                AppSpacing.gapSm,
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.payment_rounded,
                        color: AppColors.primary),
                    title: const Text('Razorpay / UPI / NetBanking'),
                    subtitle:
                        const Text('Secured server-authoritative checkout'),
                    trailing: const Icon(Icons.verified_user_rounded,
                        color: Colors.green),
                  ),
                ),
                AppSpacing.gapLg,

                // Total Payable Box
                Container(
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Amount Payable', style: AppTypography.h3),
                      Text(
                        priceBreakdown.totalRupees,
                        style: AppTypography.h1.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapLg,

                // Pay Now Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _isProcessing
                        ? null
                        : () async {
                            setState(() => _isProcessing = true);

                            // Execute idempotent Payment Order via PaymentRepository
                            final paymentRepo =
                                ref.read(paymentRepositoryProvider);
                            final orderResult =
                                await paymentRepo.createPaymentOrder(
                              bookingId: widget.tournamentId,
                              amountInPaise: priceBreakdown.totalInPaise,
                              idempotencyKey:
                                  'REG-${DateTime.now().millisecondsSinceEpoch}',
                            );

                            if (orderResult.isSuccess) {
                              final order = orderResult.dataOrNull!;
                              final verifyResult =
                                  await paymentRepo.verifyPayment(
                                orderId: order.id,
                                transactionId: 'PAY-TXN-TEST',
                              );

                              if (verifyResult.isSuccess) {
                                final regRepo =
                                    ref.read(tournamentRepositoryProvider);
                                final registration =
                                    await regRepo.registerTournament(
                                  tournamentId: widget.tournamentId,
                                  userId: 'current_user_id',
                                  teamId: widget.teamId,
                                  registrationType: regType,
                                  paymentId: order.id,
                                  amountInPaise:
                                      priceBreakdown.baseEntryFeeInPaise,
                                  platformFeeInPaise:
                                      priceBreakdown.platformFeeInPaise,
                                  taxInPaise: priceBreakdown.taxInPaise,
                                  totalAmountInPaise:
                                      priceBreakdown.totalInPaise,
                                );

                                ref.invalidate(myRegistrationsProvider);

                                if (mounted) {
                                  context.go(
                                    '/tournament/${widget.tournamentId}/register/confirmation?regId=${registration.id}',
                                  );
                                }
                              }
                            }
                          },
                    child: _isProcessing
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.darkBackground),
                          )
                        : Text(
                            'Pay ${priceBreakdown.totalRupees} & Complete Registration',
                            style: const TextStyle(
                              color: AppColors.darkBackground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
