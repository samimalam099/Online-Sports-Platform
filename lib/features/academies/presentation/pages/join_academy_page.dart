import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/admission_price_calculator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../domain/entities/academy_batch.dart';
import '../../domain/entities/academy_membership.dart';
import '../../domain/entities/pricing_plan.dart';
import '../providers/academy_providers.dart';
import '../providers/booking_providers.dart';
import '../widgets/admission_summary_card.dart';
import '../widgets/digital_membership_card.dart';

class JoinAcademyPage extends ConsumerStatefulWidget {
  final String academyId;

  const JoinAcademyPage({super.key, required this.academyId});

  @override
  ConsumerState<JoinAcademyPage> createState() => _JoinAcademyPageState();
}

class _JoinAcademyPageState extends ConsumerState<JoinAcademyPage> {
  int _currentStep =
      0; // 0: Batch & Plan, 1: Summary & Confirm, 2: Payment, 3: Success Result
  AcademyBatch? _selectedBatch;
  AcademyPricingPlan? _selectedPlan;
  AcademyMembership? _createdMembership;
  bool _isProcessingPayment = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final academyAsync = ref.watch(academyDetailProvider(widget.academyId));
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Academy Admission'),
      ),
      body: SafeArea(
        child: academyAsync.when(
          data: (academy) {
            if (academy == null) {
              return const AppErrorView(message: 'Academy details not found.');
            }

            _selectedBatch ??=
                academy.batches.isNotEmpty ? academy.batches.first : null;
            _selectedPlan ??= academy.pricingPlans.isNotEmpty
                ? academy.pricingPlans.first
                : null;

            return SingleChildScrollView(
              padding: AppSpacing.insetAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step Indicator Header
                  Row(
                    children: [
                      _buildStepIndicator(0, 'Batch & Plan'),
                      const Expanded(child: Divider()),
                      _buildStepIndicator(1, 'Review'),
                      const Expanded(child: Divider()),
                      _buildStepIndicator(2, 'Payment'),
                    ],
                  ),
                  AppSpacing.gapLg,

                  // STEP 0: Batch & Plan Selection
                  if (_currentStep == 0) ...[
                    Text('Select Batch & Timing',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    AppSpacing.gapSm,
                    Column(
                      children: academy.batches.map((b) {
                        final isSelected = _selectedBatch?.id == b.id;
                        return AppCard(
                          onTap: () => setState(() => _selectedBatch = b),
                          backgroundColor: isSelected
                              ? AppColors.primary.withAlpha(25)
                              : null,
                          child: Row(
                            children: [
                              Radio<String>(
                                value: b.id,
                                groupValue: _selectedBatch?.id,
                                onChanged: (_) =>
                                    setState(() => _selectedBatch = b),
                                activeColor: AppColors.primary,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(b.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Text(
                                        '${b.days.join(" / ")} • ${b.startTime} - ${b.endTime}',
                                        style: theme.textTheme.bodySmall),
                                    Text(
                                        '${b.availableSeats}/${b.capacity} seats available',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.primary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    AppSpacing.gapLg,
                    Text('Select Membership Plan',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    AppSpacing.gapSm,
                    Column(
                      children: academy.pricingPlans.map((p) {
                        final isSelected = _selectedPlan?.id == p.id;
                        return AppCard(
                          onTap: () => setState(() => _selectedPlan = p),
                          backgroundColor: isSelected
                              ? AppColors.primary.withAlpha(25)
                              : null,
                          child: Row(
                            children: [
                              Radio<String>(
                                value: p.id,
                                groupValue: _selectedPlan?.id,
                                onChanged: (_) =>
                                    setState(() => _selectedPlan = p),
                                activeColor: AppColors.primary,
                              ),
                              Expanded(
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(p.name,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        Text(p.duration,
                                            style: theme.textTheme.bodySmall),
                                      ],
                                    ),
                                    Text('₹${p.price.toInt()}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppColors.primary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    AppSpacing.gapLg,
                    AppButton(
                      text: 'Continue to Summary',
                      onPressed:
                          (_selectedBatch != null && _selectedPlan != null)
                              ? () => setState(() => _currentStep = 1)
                              : null,
                    ),
                  ]

                  // STEP 1: Admission Summary & Player Details Confirmation
                  else if (_currentStep == 1) ...[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Player Profile Information',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          AppSpacing.gapSm,
                          Text('Name: ${user?.name ?? "Player Name"}',
                              style: theme.textTheme.bodyMedium),
                          Text('Phone: ${user?.phone ?? "+91 9876543210"}',
                              style: theme.textTheme.bodyMedium),
                          Text('Selected Sport: ${academy.sports.first}',
                              style: theme.textTheme.bodyMedium),
                          Text('Selected Batch: ${_selectedBatch?.name}',
                              style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,

                    // Summary Fee Breakdown Card
                    AdmissionSummaryCard(
                      basePaise: AdmissionPriceCalculator.rupeesToPaise(
                          _selectedPlan?.price ?? 2000),
                      platformFeePaise: AdmissionPriceCalculator.rupeesToPaise(
                          (_selectedPlan?.price ?? 2000) * 0.02),
                      taxPaise: AdmissionPriceCalculator.rupeesToPaise(
                          (_selectedPlan?.price ?? 2000) * 1.02 * 0.18),
                      totalPaise: AdmissionPriceCalculator.rupeesToPaise(
                          (_selectedPlan?.price ?? 2000) * 1.02 * 1.18),
                    ),
                    AppSpacing.gapLg,

                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: 'Back',
                            variant: AppButtonVariant.outlined,
                            onPressed: () => setState(() => _currentStep = 0),
                          ),
                        ),
                        AppSpacing.gapMd,
                        Expanded(
                          child: AppButton(
                            text: 'Proceed to Payment',
                            onPressed: () => _startPayment(academy.name),
                          ),
                        ),
                      ],
                    ),
                  ]

                  // STEP 2: Mock Payment Processing
                  else if (_currentStep == 2) ...[
                    if (_isProcessingPayment)
                      const Column(
                        children: [
                          AppLoading(
                              message:
                                  'Verifying payment with backend gateway...'),
                          AppSpacing.gapMd,
                          Text('Idempotency key verified. Reserving seat...'),
                        ],
                      )
                    else
                      Column(
                        children: [
                          const Icon(Icons.payment_rounded,
                              size: 64, color: AppColors.primary),
                          AppSpacing.gapMd,
                          Text('Payment Initiated',
                              style: theme.textTheme.titleLarge),
                          AppSpacing.gapSm,
                          const Text(
                              'Click button below to simulate successful payment order.'),
                          AppSpacing.gapLg,
                          AppButton(
                            text: 'Simulate Successful Payment',
                            onPressed: () =>
                                _simulatePaymentSuccess(academy.name),
                          ),
                        ],
                      ),
                  ]

                  // STEP 3: Digital Membership Result Screen
                  else if (_currentStep == 3 && _createdMembership != null) ...[
                    const Center(
                      child: Column(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              size: 64, color: AppColors.success),
                          AppSpacing.gapSm,
                          Text(
                            'Admission Confirmed!',
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.success),
                          ),
                          Text('Welcome to your new sports academy family.'),
                        ],
                      ),
                    ),
                    AppSpacing.gapLg,

                    // Digital Membership Badge Widget
                    DigitalMembershipCard(membership: _createdMembership!),
                    AppSpacing.gapLg,

                    AppButton(
                      text: 'Go to My Academies',
                      onPressed: () {
                        context.go('/my-academies');
                      },
                    ),
                  ],
                ],
              ),
            );
          },
          loading: () =>
              const AppLoading(message: 'Loading admission options...'),
          error: (err, _) => AppErrorView(message: err.toString()),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _currentStep >= step;
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: isActive ? AppColors.primary : AppColors.darkBorder,
          child: Text(
            '${step + 1}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? AppColors.darkBackground : Colors.white,
            ),
          ),
        ),
        AppSpacing.gapXs,
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  void _startPayment(String academyName) async {
    setState(() {
      _currentStep = 2;
      _isProcessingPayment = true;
    });

    await Future.delayed(const Duration(milliseconds: 1000));
    _simulatePaymentSuccess(academyName);
  }

  void _simulatePaymentSuccess(String academyName) async {
    setState(() => _isProcessingPayment = true);

    final admissionRepo = ref.read(academyAdmissionRepositoryProvider);
    final paymentRepo = ref.read(paymentRepositoryProvider);

    // 1. Create Draft
    final draftResult = await admissionRepo.createAdmissionDraft(
      academyId: widget.academyId,
      academyName: academyName,
      sportName: _selectedBatch?.sportName ?? 'Cricket',
      batchId: _selectedBatch?.id ?? 'b1',
      batchName: _selectedBatch?.name ?? 'Beginner Batch',
      planId: _selectedPlan?.id ?? 'p1',
      planName: _selectedPlan?.name ?? 'Monthly',
      basePriceInRupees: _selectedPlan?.price ?? 2000,
    );

    if (draftResult.isSuccess) {
      final booking = draftResult.dataOrNull!;

      // 2. Create Payment Order
      final orderResult = await paymentRepo.createPaymentOrder(
        bookingId: booking.id,
        amountInPaise: booking.totalAmountInPaise,
        idempotencyKey: 'idemp_${booking.id}',
      );

      if (orderResult.isSuccess) {
        final order = orderResult.dataOrNull!;

        // 3. Verify Payment & Confirm Membership
        await paymentRepo.verifyPayment(
          orderId: order.orderId,
          transactionId: 'txn_mock_${DateTime.now().millisecondsSinceEpoch}',
        );

        final memResult = await admissionRepo.confirmAdmission(
          bookingId: booking.id,
          paymentId: order.id,
        );

        if (memResult.isSuccess) {
          ref.invalidate(myMembershipsProvider);
          ref.invalidate(myBookingsProvider);
          ref.invalidate(paymentHistoryProvider);

          setState(() {
            _createdMembership = memResult.dataOrNull;
            _currentStep = 3;
            _isProcessingPayment = false;
          });
        }
      }
    }
  }
}
