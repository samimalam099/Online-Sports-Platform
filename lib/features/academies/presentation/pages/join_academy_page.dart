import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_month_strip.dart';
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

  const JoinAcademyPage({
    super.key,
    required this.academyId,
    this.initialPlanId,
  });

  @override
  ConsumerState<JoinAcademyPage> createState() => _JoinAcademyPageState();
}

class _JoinAcademyPageState extends ConsumerState<JoinAcademyPage> {
  final Set<String> _selectedSports = {'badminton'};
  Set<String> _selectedMonths = {'2026-09'};
  String _selectedBatchId = 'batch_101';
  String _selectedPlanId = 'plan_101_monthly';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _mockBatches = [
    {
      'id': 'batch_101',
      'time': '06:00 AM',
      'label': 'Morning Junior',
      'status': 'available',
      'price': 2500,
    },
    {
      'id': 'batch_102',
      'time': '07:00 AM',
      'label': 'Morning Pro',
      'status': 'available',
      'price': 2500,
    },
    {
      'id': 'batch_103',
      'time': '08:00 AM',
      'label': 'Morning Elite',
      'status': 'available',
      'price': 2500,
    },
    {
      'id': 'batch_104',
      'time': '04:00 PM',
      'label': 'Evening Beginner',
      'status': 'booked', // Closed / Full
      'price': 2500,
    },
    {
      'id': 'batch_105',
      'time': '05:00 PM',
      'label': 'Evening Advanced',
      'status': 'available',
      'price': 2500,
    },
    {
      'id': 'batch_106',
      'time': '06:00 PM',
      'label': 'Night League',
      'status': 'available',
      'price': 2500,
    },
  ];

  static const List<String> _sportsList = [
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Volleyball',
    'Table Tennis',
    'Athletics',
    'Chess',
    'Combat Sports',
    'Swimming',
    'Squash',
    'Golf',
    'Hockey',
    'Skating',
    'Kabaddi',
    'Kho-Kho',
    'Archery',
    'Shooting',
    'Martial Arts',
    'Esports',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialPlanId != null) {
      _selectedPlanId = widget.initialPlanId!;
    }
  }

  Future<void> _handleJoin(int netTotal) async {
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
          await _executeAcademyAdmission(netTotal);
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
            description: 'Academy Membership Enrollment',
          );
      ref.invalidate(userWalletProvider);

      await _executeAcademyAdmission(netTotal);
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

  Future<void> _executeAcademyAdmission([int? admissionFee]) async {
    setState(() => _isLoading = true);
    final repo = ref.read(academyMembershipRepoProvider);
    final currentUser = ref.read(currentUserProvider);
    final sports = ref.read(allSportsProvider).valueOrNull ?? [];

    final selectedSportRaw =
        _selectedSports.isNotEmpty ? _selectedSports.first : 'cricket';
    final matchedSport = sports.cast<dynamic>().firstWhere(
          (s) =>
              s.slug.toString().toLowerCase() == selectedSportRaw.toLowerCase() ||
              s.name.toString().toLowerCase() == selectedSportRaw.toLowerCase() ||
              s.id.toString() == selectedSportRaw,
          orElse: () => null,
        );
    final resolvedSportId = matchedSport?.id?.toString() ?? selectedSportRaw;

    final res = await repo.joinAcademy(
      userId: currentUser?.id ?? 'usr_101',
      academyId: widget.academyId,
      sportId: resolvedSportId,
      batchId: _selectedBatchId,
      planId: _selectedPlanId,
      paymentMethod: 'WALLET',
      fee: (admissionFee ?? 2500).toDouble(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Academy enrollment completed successfully via Playxera Wallet!')),
      );
      context.go('/academies');
    } else {
      final msg = res.failureOrNull?.message ?? 'Failed to join academy';
      if (msg.contains('401') || msg.contains('Unauthorized')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please log in to enroll in this academy.')),
        );
        context.push('/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    }
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final academyAsync = ref.watch(academyDetailProvider(widget.academyId));

    final monthsCount = _selectedMonths.isEmpty ? 1 : _selectedMonths.length;
    const baseMonthlyFee = 2500;
    final grossTotal = baseMonthlyFee * monthsCount;
    final discountPercent = monthsCount >= 6
        ? 15
        : monthsCount >= 3
            ? 10
            : 0;
    final discountAmount = (grossTotal * discountPercent) ~/ 100;
    final netTotal = grossTotal - discountAmount;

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
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.school_rounded,
                            color: AppColors.primary, size: 28),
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
            const SizedBox(height: 20),

            // Step 1: Select Sport (Horizontal Scrollable Sports Navigation Bar)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Step 1: Select Sport',
                    style: AppTypography.h3
                        .copyWith(fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_selectedSports.length} Selected',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _sportsList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final sport = _sportsList[index];
                  final sportKey = sport.toLowerCase();
                  final isSelected = _selectedSports.contains(sportKey);
                  return FilterChip(
                    showCheckmark: isSelected,
                    label: Text(sport),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: theme.cardTheme.color,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedSports.add(sportKey);
                        } else {
                          if (_selectedSports.length > 1) {
                            _selectedSports.remove(sportKey);
                          }
                        }
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // Step 2: Select Month (1 Month to 1 Year Extended Enrollment)
            AppMonthStrip(
              selectedMonths: _selectedMonths,
              onMonthsChanged: (months) {
                setState(() => _selectedMonths = months);
              },
            ),
            const SizedBox(height: 22),

            // Step 3: Available Training Batches & Timings (Green / Blue / Red Cards Grid)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Step 3: Available Training Batches',
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.h3
                              .copyWith(fontWeight: FontWeight.bold)),
                      const Text(
                        'Select preferred training time & batch schedule',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11, color: AppColors.lightTextSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _buildLegendItem(const Color(0xFF2563EB), 'Selected'),
                    _buildLegendItem(Colors.grey.shade400, 'Available'),
                    _buildLegendItem(const Color(0xFFEF4444), 'Closed'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.0,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _mockBatches.length,
              itemBuilder: (context, index) {
                final batch = _mockBatches[index];
                final isSelected = _selectedBatchId == batch['id'];
                final isBooked = batch['status'] == 'booked';

                Color bgColor;
                Color borderColor;
                Color textColor;
                Color subTextColor;

                if (isSelected) {
                  bgColor = const Color(0xFF2563EB); // Electric Blue
                  borderColor = const Color(0xFF2563EB);
                  textColor = Colors.white;
                  subTextColor = Colors.white.withAlpha(220);
                } else if (!isBooked) {
                  bgColor = theme.cardTheme.color ?? Colors.white;
                  borderColor = const Color(0xFF22C55E); // Green border
                  textColor = isDark ? Colors.white : AppColors.textPrimary;
                  subTextColor = AppColors.textSecondary;
                } else {
                  bgColor = const Color(0xFFEF4444); // Red fill
                  borderColor = const Color(0xFFEF4444);
                  textColor = Colors.white;
                  subTextColor = Colors.white.withAlpha(220);
                }

                return InkWell(
                  onTap: isBooked
                      ? null
                      : () {
                          setState(() => _selectedBatchId = batch['id']);
                        },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          batch['time'],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isBooked ? 'FULL' : '₹${batch['price']}/mo',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                isBooked ? FontWeight.w900 : FontWeight.bold,
                            color: subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),

            // Step 4: Payment Method (Playxera Wallet)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Step 4: Payment Method',
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded,
                          size: 14, color: AppColors.primary),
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
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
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
                                    color: hasEnough
                                        ? AppColors.primaryGreen
                                        : AppColors.error,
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
                      if (walletAsync.asData != null &&
                          walletAsync.asData!.value.balance < netTotal)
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
                          label: const Text('Add Money',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 22),

            // Multi-Month Fee Summary Card
            Container(
              padding: AppSpacing.insetAllMd,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.primary.withAlpha(50), width: 1),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Monthly Tuition ($monthsCount Month(s))',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                      Text('₹$grossTotal',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (discountAmount > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            'Multi-Month Discount ($discountPercent% Bundle OFF)',
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF16A34A))),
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
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                      Text('Included',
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
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.bold)),
                      Text('₹$netTotal',
                          style: AppTypography.h2.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Submit Button
            Consumer(
              builder: (context, ref, _) {
                final walletAsync = ref.watch(userWalletProvider);
                final currentWallet = walletAsync.asData?.value;
                final hasEnough =
                    currentWallet != null && currentWallet.balance >= netTotal;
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
                              _handleJoin(netTotal);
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
                                    ? 'PAY ₹$netTotal VIA WALLET & JOIN ($monthsCount Mo)'
                                    : 'ADD ₹${shortfall.toStringAsFixed(2)} TO WALLET TO JOIN',
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold),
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

