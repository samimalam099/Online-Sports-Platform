import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../grounds/presentation/widgets/reservation_countdown_timer.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../providers/academy_providers.dart';

import '../../../../core/localization/app_localizations.dart';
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
  bool _hasAcceptedPolicy = false;
  // ponytail: client-side 10m hold timer until backend adds academy slot reservations.
  late final DateTime _reservationExpiresAt =
      DateTime.now().add(const Duration(minutes: 10));

  int get _monthsCount => (widget.extraData?['monthsCount'] as int?) ?? 1;
  int get _slotsCount {
    final fromCount = widget.extraData?['slotsCount'] as int?;
    if (fromCount != null && fromCount > 0) return fromCount;
    final ids = widget.extraData?['slotIds'];
    if (ids is List && ids.isNotEmpty) return ids.length;
    return 1;
  }
  String get _slotTime => widget.extraData?['slotTime']?.toString() ?? '06:00 AM - 08:00 AM';
  String get _slotLabel => widget.extraData?['slotLabel']?.toString() ?? 'Morning Practice Batch';
  List<String> get _selectedMonths =>
      (widget.extraData?['selectedMonths'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
      ['2026-10'];

  Future<void> _handleJoin(int netTotal, {String? sportName}) async {
    if (_isLoading) return;

    if (netTotal > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Paid academy enrollment is temporarily unavailable until secure server-side payment is enabled.'),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _executeAcademyAdmission(netTotal, sportName: sportName);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      final errStr = e.toString();
      if (errStr.contains('401') || errStr.contains('Unauthorized')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Please log in to enroll in this academy.')),
          ),
        );
        context.push('/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Enrollment failed: {errStr}', {'errStr': '$errStr'}))),
        );
      }
    }
  }

  Future<void> _executeAcademyAdmission(
    int netTotal, {
    String? sportName,
  }) async {
    final sports = ref.read(allSportsProvider).valueOrNull ?? [];
    final chosenSport =
        (sportName != null && sportName.isNotEmpty) ? sportName : 'Cricket';

    final matchedSport = sports.cast<dynamic>().firstWhere(
          (s) =>
              s.slug.toString().toLowerCase() == chosenSport.toLowerCase() ||
              s.name.toString().toLowerCase() == chosenSport.toLowerCase() ||
              s.id.toString() == chosenSport,
          orElse: () => null,
        );

    final resolvedSportId = matchedSport?.id?.toString() ?? chosenSport;
    final planSummary = '$_monthsCount Month(s) Practice ($_slotTime)';

    // Backend is the sole source of truth. Never create a local fallback.
    final remoteDS = ref.read(academyRemoteDataSourceProvider);
    final membership = await remoteDS.joinAcademy(
      academyId: widget.academyId,
      sportId: resolvedSportId,
      fee: netTotal.toDouble(),
      planName: planSummary,
    );

    final membershipId = membership['id']?.toString();
    if (membershipId == null || membershipId.isEmpty) {
      throw StateError(
        'Backend did not return a valid membership record.',
      );
    }

    ref.invalidate(academyDetailProvider(widget.academyId));

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Academy enrollment submitted successfully.')),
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

    final academyData = academyAsync.asData?.value;
    final baseMonthlyFee = (widget.extraData?['baseMonthlyFee'] as num?)?.toDouble() ??
        (academyData?.startingPrice ?? 2500.0);
    final grossTotal = (baseMonthlyFee * _monthsCount * _slotsCount).toInt();
    final netTotal = grossTotal;
    final chosenSport = (academyData?.sports.isNotEmpty ?? false)
        ? academyData!.sports.first
        : 'Sports Practice';

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Review Enrollment Summary')),
        actions: [
          IconButton(
            tooltip: context.tr('Home'),
            icon: const Icon(Icons.home_rounded),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: Padding(
        padding: AppSpacing.insetAllMd,
        child: Column(
          children: [
            // Active 10-minute Reservation Countdown Timer (matching Ground Checkout)
            ReservationCountdownTimer(
              expiresAt: _reservationExpiresAt,
              onExpired: () {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.tr('Your slot hold expired. Please select your batch again.'),
                    ),
                    backgroundColor: AppColors.error,
                  ),
                );
                context.pop();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: SingleChildScrollView(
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
                              context.tr('{address}, {city} • ⭐ {rating} ({reviewCount} reviews)', {'address': '${academy.address}', 'city': '${academy.city}', 'rating': '${academy.rating}', 'reviewCount': '${academy.reviewCount}'}),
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
                            context.tr('Selected Plan & Slot'),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Practice Slot:'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$_slotLabel ($_slotTime)',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Duration:'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _selectedMonths.isNotEmpty
                              ? '$_monthsCount Month(s) (${_selectedMonths.join(', ')})'
                              : '$_monthsCount Month(s)',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('Base Monthly Rate:'), style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        context.tr('₹{toInt}/mo', {'toInt': '${baseMonthlyFee.toInt()}'}),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Fee Breakdown (matching Ground Checkout)
            Text(
              context.tr('Fee Breakdown'),
              style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.xs),
            _buildFeeRow(
              _slotsCount > 1
                  ? 'Monthly Tuition ($_monthsCount Month(s) × $_slotsCount Slot(s))'
                  : context.tr('Monthly Tuition ({monthsCount} Month(s))',
                      {'monthsCount': '$_monthsCount'}),
              '₹$grossTotal',
            ),
            _buildFeeRow(context.tr('Subtotal'), '₹$grossTotal'),
            const Divider(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Total Payable'),
                  style: AppTypography.h2.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '₹$netTotal',
                  style: AppTypography.h1.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Cancellation & Refund Policy Disclosure Card (matching Ground Checkout)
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
                    '≥ 24 hours prior to batch:',
                    '100% full refund',
                    AppColors.primaryGreen,
                  ),
                  _buildPolicyBullet(
                    '12 to 24 hours prior to batch:',
                    '50% refund (50% retained)',
                    Colors.orange,
                  ),
                  _buildPolicyBullet(
                    '< 12 hours prior to batch:',
                    'Non-refundable (0%)',
                    AppColors.error,
                  ),
                  _buildPolicyBullet(
                    'Academy/unforeseen cancellation:',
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

            // Payment Method Section (matching Ground Checkout)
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
                            const Icon(Icons.bolt_rounded,
                                size: 14, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(
                              context.tr('1-Tap Fast Pay'),
                              style: const TextStyle(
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
                          border:
                              Border.all(color: AppColors.primary, width: 1.5),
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
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14),
                                  ),
                                  const SizedBox(height: 2),
                                  walletAsync.when(
                                    data: (w) {
                                      final hasEnough = w.balance >= netTotal;
                                      return Text(
                                        hasEnough
                                            ? context.tr(
                                                'Available: ₹{toStringAsFixed} (Sufficient)',
                                                {
                                                  'toStringAsFixed': w.balance
                                                      .toStringAsFixed(2)
                                                },
                                              )
                                            : context.tr(
                                                'Available: ₹{toStringAsFixed} (Need ₹{toStringAsFixed2} more)',
                                                {
                                                  'toStringAsFixed': w.balance
                                                      .toStringAsFixed(2),
                                                  'toStringAsFixed2':
                                                      (netTotal - w.balance)
                                                          .toStringAsFixed(2),
                                                },
                                              ),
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
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    error: (_, __) => Text(
                                      context.tr('Wallet available'),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (walletAsync.asData != null &&
                                walletAsync.asData!.value.balance < netTotal)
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
                                icon: const Icon(Icons.add_rounded, size: 14),
                                label: Text(
                                  context.tr('Add Money'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Mandatory Explicit Policy Checkbox (matching Ground Checkout)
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
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.primary,
                title: Text(
                  context.tr(
                    'I have read and agree to the Playxera Terms & Conditions, Academy Enrollment Policy, and Refund Policy.',
                  ),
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
            const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // Sticky Bottom Button (matching Ground Checkout)
            Consumer(
              builder: (context, ref, _) {
                final walletAsync = ref.watch(userWalletProvider);
                final currentWallet = walletAsync.asData?.value;
                final hasEnough =
                    currentWallet != null && currentWallet.balance >= netTotal;
                final shortfall = (currentWallet != null && !hasEnough)
                    ? (netTotal - currentWallet.balance)
                    : 0.0;

                return SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: (!_hasAcceptedPolicy || _isLoading)
                        ? null
                        : () {
                            if (currentWallet != null && !hasEnough) {
                              context.push(AppRoutes.wallet);
                              return;
                            }
                            _handleJoin(netTotal, sportName: chosenSport);
                          },
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                (netTotal == 0)
                                    ? Icons.check_circle_outline_rounded
                                    : (hasEnough
                                        ? Icons.account_balance_wallet_rounded
                                        : Icons.add_circle_outline_rounded),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                (netTotal == 0)
                                    ? context.tr('JOIN ACADEMY')
                                    : (hasEnough
                                        ? context.tr(
                                            'Pay {totalRupees} via Wallet',
                                            {'totalRupees': '₹$netTotal'},
                                          )
                                        : context.tr(
                                            'Add ₹{toStringAsFixed} to Wallet to Pay',
                                            {
                                              'toStringAsFixed':
                                                  shortfall.toStringAsFixed(2),
                                            },
                                          )),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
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
      ),
    );
  }

  Widget _buildFeeRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: AppTypography.bodySmall
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style:
                AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildPolicyBullet(
    String timeFrame,
    String refundRule,
    Color ruleColor,
  ) {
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
                  height: 1.35,
                ),
                children: [
                  TextSpan(text: '$timeFrame '),
                  TextSpan(
                    text: refundRule,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ruleColor,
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
