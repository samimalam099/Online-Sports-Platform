import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/widgets/top_up_and_pay_sheet.dart';
import '../../../payments/presentation/widgets/wallet_pin_dialog.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../providers/academy_providers.dart';
import '../providers/academy_system_providers.dart';

class JoinAcademyPage extends ConsumerStatefulWidget {
  final String academyId;
  final String? initialPlanId;
  final Map<String, dynamic>? extraData;

  const JoinAcademyPage({
    super.key,
    required this.academyId,
    this.initialPlanId,
    this.extraData,
  });

  @override
  ConsumerState<JoinAcademyPage> createState() => _JoinAcademyPageState();
}

class _JoinAcademyPageState extends ConsumerState<JoinAcademyPage> {
  bool _isLoading = false;

  int get _monthsCount => (widget.extraData?['monthsCount'] as int?) ?? 1;
  String get _slotTime => widget.extraData?['slotTime']?.toString() ?? '06:00 AM - 08:00 AM';
  String get _slotLabel => widget.extraData?['slotLabel']?.toString() ?? 'Morning Practice Batch';
  String get _slotId => widget.extraData?['slotId']?.toString() ?? 'slot_101';
  List<String> get _selectedMonths =>
      (widget.extraData?['selectedMonths'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
      ['2026-10'];

  Future<void> _handleJoin(int netTotal, {String? sportName}) async {
    if (netTotal > 0) {
      final pinOk = await WalletPinDialog.promptPinIfRequired(
        context,
        ref,
        amount: netTotal.toDouble(),
        title: 'Authorize Academy Enrollment',
        subtitle: 'Enter your 4-digit PIN to confirm academy enrollment',
      );
      if (!pinOk) return;
    }

    final wallet = await ref.read(userWalletProvider.future);
    if (!mounted) return;
    if (wallet.balance < netTotal) {
      await TopUpAndPaySheet.show(
        context,
        requiredAmount: netTotal.toDouble(),
        currentBalance: wallet.balance,
        referenceId: widget.academyId,
        referenceType: 'ACADEMY_MEMBERSHIP',
        description: 'Academy Membership Enrollment',
        onSuccess: (paymentTxnId) async {
          await _executeAcademyAdmission(netTotal, sportName: sportName);
        },
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // 1. Pay directly from wallet ledger
      await ref.read(walletActionsProvider).payFromWallet(
            amount: netTotal.toDouble(),
            referenceId: widget.academyId,
            referenceType: 'ACADEMY_MEMBERSHIP',
            description: 'Academy Membership Enrollment ($_slotTime)',
          );
      ref.invalidate(userWalletProvider);

      await _executeAcademyAdmission(netTotal, sportName: sportName);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final errStr = e.toString();
      if (errStr.contains('401') || errStr.contains('Unauthorized')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please log in to enroll in this academy.')),
        );
        context.push('/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $errStr')),
        );
      }
    }
  }

  Future<void> _executeAcademyAdmission(int netTotal, {String? sportName}) async {
    setState(() => _isLoading = true);
    final currentUser = ref.read(currentUserProvider);
    final sports = ref.read(allSportsProvider).valueOrNull ?? [];

    final chosenSport = (sportName != null && sportName.isNotEmpty) ? sportName : 'Cricket';
    final matchedSport = sports.cast<dynamic>().firstWhere(
          (s) =>
              s.slug.toString().toLowerCase() == chosenSport.toLowerCase() ||
              s.name.toString().toLowerCase() == chosenSport.toLowerCase() ||
              s.id.toString() == chosenSport,
          orElse: () => null,
        );
    final resolvedSportId = matchedSport?.id?.toString() ?? chosenSport;
    final planSummary = '$_monthsCount Month(s) Practice ($_slotTime)';

    // 1. Connect directly to Backend API to create membership & credit partner
    final remoteDS = ref.read(academyRemoteDataSourceProvider);
    try {
      await remoteDS.joinAcademy(
        academyId: widget.academyId,
        sportId: resolvedSportId,
        fee: netTotal.toDouble(),
        planName: planSummary,
      );
    } catch (e) {
      debugPrint('Backend joinAcademy response/error: $e');
    }

    // 2. Also record in local repository state
    final repo = ref.read(academyMembershipRepoProvider);
    await repo.joinAcademy(
      userId: currentUser?.id ?? 'usr_101',
      academyId: widget.academyId,
      sportId: resolvedSportId,
      batchId: _slotId,
      planId: planSummary,
      paymentMethod: 'WALLET',
      fee: netTotal.toDouble(),
    );

    ref.invalidate(userWalletProvider);
    ref.invalidate(academyDetailProvider(widget.academyId));

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 Academy enrollment completed successfully via Playxera Wallet!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 4),
      ),
    );
    context.go('/academy/${widget.academyId}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final academyAsync = ref.watch(academyDetailProvider(widget.academyId));

    final passedFee = (widget.extraData?['fee'] as num?)?.toDouble();
    final academyData = academyAsync.asData?.value;
    final baseMonthlyFee = (widget.extraData?['baseMonthlyFee'] as num?)?.toDouble() ??
        (academyData?.startingPrice ?? 2500.0);
    final grossTotal = (baseMonthlyFee * _monthsCount).toInt();
    final discountPercent = _monthsCount >= 6 ? 15 : (_monthsCount >= 3 ? 10 : 0);
    final discountAmount = (grossTotal * discountPercent) ~/ 100;
    final netTotal = passedFee?.toInt() ?? (grossTotal - discountAmount);
    final chosenSport = (academyData?.sports.isNotEmpty ?? false)
        ? academyData!.sports.first
        : 'Sports Practice';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academy Membership Enrollment'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.insetAllMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Academy Profile Summary Header
            academyAsync.when(
              data: (academy) {
                if (academy == null) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.primary.withAlpha(40), width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: academy.coverImage.isNotEmpty
                            ? Image.network(
                                ImageUrlHelper.normalize(academy.coverImage),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.school_rounded,
                                  color: AppColors.primary,
                                  size: 28,
                                ),
                              )
                            : const Icon(
                                Icons.school_rounded,
                                color: AppColors.primary,
                                size: 28,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    academy.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.h3.copyWith(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (academy.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified_rounded,
                                      color: Color(0xFF16A34A), size: 18),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${academy.address}, ${academy.city} • ⭐ ${academy.rating} (${academy.reviewCount} reviews)',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall
                                  .copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),

            // Selected Plan & Slot Summary Card (Clean & Direct)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withAlpha(40), width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.sports_score_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Selected Plan & Slot',
                            style: AppTypography.h3.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          chosenSport,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Practice Slot:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        '$_slotLabel ($_slotTime)',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Duration:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        '$_monthsCount Month(s) (${_selectedMonths.join(', ')})',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Base Monthly Rate:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        '₹${baseMonthlyFee.toInt()}/mo',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Payment Method Section (Direct)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Method',
                  style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded, size: 14, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        '1-Tap Fast Pay',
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
                            const Text(
                              'Playxera Wallet',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            walletAsync.when(
                              data: (w) {
                                final hasEnough = w.balance >= netTotal;
                                return Text(
                                  hasEnough
                                      ? 'Available: ₹${w.balance.toStringAsFixed(2)} (Sufficient)'
                                      : 'Available: ₹${w.balance.toStringAsFixed(2)} (Need ₹${(netTotal - w.balance).toStringAsFixed(2)} more)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: hasEnough ? AppColors.primaryGreen : AppColors.error,
                                  ),
                                );
                              },
                              loading: () => const Text(
                                'Loading balance...',
                                style: TextStyle(fontSize: 12),
                              ),
                              error: (_, __) => const Text(
                                'Wallet available',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (walletAsync.asData != null && walletAsync.asData!.value.balance < netTotal)
                        ElevatedButton.icon(
                          onPressed: () => context.push(AppRoutes.wallet),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 14),
                          label: const Text('Add Money',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Fee Summary & Breakdown Card
            Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withAlpha(50), width: 1),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Monthly Tuition ($_monthsCount Month(s))',
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      Text('₹$grossTotal',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (discountAmount > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Multi-Month Discount ($discountPercent% Bundle OFF)',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF16A34A))),
                        Text('-₹$discountAmount',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF16A34A),
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Taxes & Registration',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text('Included (Free)',
                          style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF16A34A),
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Enrollment Amount',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      Text('₹$netTotal',
                          style: AppTypography.h2.copyWith(
                              fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Submit Button (Pay & Join)
            Consumer(
              builder: (context, ref, _) {
                final walletAsync = ref.watch(userWalletProvider);
                final currentWallet = walletAsync.asData?.value;
                final hasEnough = currentWallet != null && currentWallet.balance >= netTotal;
                final shortfall = (currentWallet != null && !hasEnough)
                    ? netTotal - currentWallet.balance
                    : 0.0;

                return SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (currentWallet != null && !hasEnough)
                          ? AppColors.primary.withAlpha(220)
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (!hasEnough && currentWallet != null) {
                              context.push(AppRoutes.wallet);
                            } else {
                              _handleJoin(netTotal, sportName: chosenSport);
                            }
                          },
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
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
                                    ? 'PAY ₹$netTotal VIA WALLET & JOIN ACADEMY'
                                    : 'ADD ₹${shortfall.toStringAsFixed(2)} TO WALLET TO JOIN',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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
}
