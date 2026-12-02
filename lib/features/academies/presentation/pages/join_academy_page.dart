import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/image_url_helper.dart';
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

  int get _monthsCount => (widget.extraData?['monthsCount'] as int?) ?? 1;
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
        title: Text(context.tr('Academy Membership Enrollment')),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('Practice Slot:'), style: TextStyle(fontSize: 12, color: Colors.grey)),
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
                      Text(context.tr('Duration:'), style: TextStyle(fontSize: 12, color: Colors.grey)),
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
            const SizedBox(height: 20),

            // Payment Method Section (Direct)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('Payment Method'),
                  style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded, size: 14, color: AppColors.primary),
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
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            walletAsync.when(
                              data: (w) {
                                final hasEnough = w.balance >= netTotal;
                                return Text(
                                  hasEnough
                                      ? context.tr('Available: ₹{toStringAsFixed} (Sufficient)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}'})
                                      : context.tr('Available: ₹{toStringAsFixed} (Need ₹{toStringAsFixed2} more)', {'toStringAsFixed': '${w.balance.toStringAsFixed(2)}', 'toStringAsFixed2': '${(netTotal - w.balance).toStringAsFixed(2)}'}),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: hasEnough ? AppColors.primaryGreen : AppColors.error,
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
                          label: Text(context.tr('Add Money'),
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
                      Text(context.tr('Monthly Tuition ({monthsCount} Month(s))', {'monthsCount': '$_monthsCount'}),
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
                        Text(context.tr('Multi-Month Discount ({discountPercent}% Bundle OFF)', {'discountPercent': '$discountPercent'}),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('Taxes & Registration'),
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text(context.tr('Included (Free)'),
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
                      Text(context.tr('Total Enrollment Amount'),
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
                    onPressed: (_isLoading || netTotal > 0)
                        ? null
                        : () => _handleJoin(netTotal, sportName: chosenSport),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                netTotal > 0
                                    ? Icons.lock_outline_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                netTotal > 0
                                    ? context.tr('PAID ENROLLMENT UNAVAILABLE')
                                    : context.tr('JOIN ACADEMY'),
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
