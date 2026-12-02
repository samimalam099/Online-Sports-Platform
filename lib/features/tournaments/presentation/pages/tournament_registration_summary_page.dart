import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/tournament_registration_price_calculator.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/widgets/top_up_and_pay_sheet.dart';
import '../../../payments/presentation/widgets/wallet_pin_dialog.dart';
import '../../domain/entities/tournament_enums.dart';
import '../providers/tournament_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../organizer/presentation/providers/organizer_dashboard_provider.dart';

import '../../../../core/localization/app_localizations.dart';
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
        title: Text(context.tr('Checkout Summary')),
      ),
      body: tournAsync.when(
        data: (tourn) {
          if (tourn == null) {
            return Center(child: Text(context.tr('Tournament not found.')));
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
                        Text(context.tr('Venue: {venueName}', {'venueName': '${tourn.venueName}'})),
                        Text(context.tr('Dates: {startDate} – {endDate}', {'startDate': '${tourn.startDate}', 'endDate': '${tourn.endDate}'})),
                        Text(context.tr('Registration Mode: {label}', {'label': '${regType.label}'})),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Payment Method Card
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(context.tr('Payment Method'), style: AppTypography.h2),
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
                AppSpacing.gapSm,
                Builder(
                  builder: (context) {
                    final walletAsync = ref.watch(userWalletProvider);
                    final totalRupees = priceBreakdown.totalInPaise / 100.0;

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
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11)),
                            ),
                        ],
                      ),
                    );
                  },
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
                      Text(context.tr('Total Amount Payable'), style: AppTypography.h3),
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
                Consumer(
                  builder: (_, ref, __) {
                    final walletAsync = ref.watch(userWalletProvider);
                    final totalRupees = priceBreakdown.totalInPaise / 100.0;
                    final currentWallet = walletAsync.asData?.value;
                    final hasEnough = currentWallet != null &&
                        currentWallet.balance >= totalRupees;
                    final shortfall = (currentWallet != null && !hasEnough)
                        ? totalRupees - currentWallet.balance
                        : 0.0;

                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: (currentWallet != null && !hasEnough)
                              ? AppColors.primary.withAlpha(220)
                              : AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _isProcessing
                            ? null
                            : () async {
                                final pinOk = await WalletPinDialog.promptPinIfRequired(
                                  context,
                                  ref,
                                  amount: totalRupees,
                                  title: 'Authorize Tournament Registration',
                                  subtitle: 'Enter your 4-digit PIN to register for ${tourn.name}',
                                );
                                if (!pinOk) return;
                                if (!context.mounted) return;

                                if (!hasEnough && currentWallet != null) {
                                  await TopUpAndPaySheet.show(
                                    context,
                                    requiredAmount: totalRupees,
                                    currentBalance: currentWallet.balance,
                                    referenceId: widget.tournamentId,
                                    referenceType: 'TOURNAMENT_PAYMENT',
                                    description:
                                        'Tournament Registration - ${tourn.name}',
                                    onSuccess: (txnId) async {
                                      setState(() => _isProcessing = true);
                                      try {
                                        await _finalizeTournamentRegistration(
                                          txnId: txnId,
                                          regType: regType,
                                          priceBreakdown: priceBreakdown,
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
                                          setState(() => _isProcessing = false);
                                        }
                                      }
                                    },
                                  );
                                  return;
                                }

                                setState(() => _isProcessing = true);
                                try {
                                  // Pay directly from wallet ledger
                                  final walletTxn = await ref
                                      .read(walletActionsProvider)
                                      .payFromWallet(
                                        amount: totalRupees,
                                        referenceId: widget.tournamentId,
                                        referenceType: 'TOURNAMENT_PAYMENT',
                                        description:
                                            'Tournament Registration - ${tourn.name}',
                                      );

                                  final txnId = walletTxn['transactionId']
                                          ?.toString() ??
                                      'txn_wallet_tourn_${widget.tournamentId}';

                                  await _finalizeTournamentRegistration(
                                    txnId: txnId,
                                    regType: regType,
                                    priceBreakdown: priceBreakdown,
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
                                    setState(() => _isProcessing = false);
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
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    hasEnough
                                        ? Icons.account_balance_wallet_rounded
                                        : Icons.add_circle_outline_rounded,
                                    size: 18,
                                    color: AppColors.darkBackground,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    hasEnough
                                        ? context.tr('Pay {totalRupees} via Wallet & Register', {'totalRupees': '${priceBreakdown.totalRupees}'})
                                        : context.tr('Add ₹{toStringAsFixed} to Wallet to Register', {'toStringAsFixed': '${shortfall.toStringAsFixed(2)}'}),
                                    style: const TextStyle(
                                      color: AppColors.darkBackground,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }

  Future<void> _finalizeTournamentRegistration({
    required String txnId,
    required RegistrationType regType,
    required TournamentRegistrationPriceBreakdown priceBreakdown,
  }) async {
    final regRepo = ref.read(tournamentRepositoryProvider);
    final registration = await regRepo.registerTournament(
      tournamentId: widget.tournamentId,
      userId: 'current_user_id',
      teamId: widget.teamId,
      registrationType: regType,
      paymentId: txnId,
      amountInPaise: priceBreakdown.baseEntryFeeInPaise,
      platformFeeInPaise: priceBreakdown.platformFeeInPaise,
      taxInPaise: priceBreakdown.taxInPaise,
      totalAmountInPaise: priceBreakdown.totalInPaise,
    );

    ref.invalidate(myRegistrationsProvider);
    ref.invalidate(userWalletProvider);
    ref.invalidate(notificationsListProvider);
    ref.invalidate(unreadNotificationCountProvider);
    ref.invalidate(organizerDashboardDataProvider);
    ref.invalidate(tournamentsListProvider);
    ref.invalidate(tournamentDetailsProvider(widget.tournamentId));

    if (mounted) {
      context.go(
        '/tournament/${widget.tournamentId}/register/confirmation?regId=${registration.id}',
      );
    }
  }
}
