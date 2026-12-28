import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_month_strip.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class CoachBookPage extends ConsumerStatefulWidget {
  final String coachId;

  const CoachBookPage({super.key, required this.coachId});

  @override
  ConsumerState<CoachBookPage> createState() => _CoachBookPageState();
}

class _CoachBookPageState extends ConsumerState<CoachBookPage> {
  final TextEditingController _locationNotesController =
      TextEditingController();
  bool _isReserving = false;

  @override
  void dispose() {
    _locationNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coachAsync = ref.watch(coachDetailsProvider(widget.coachId));
    final selectedTypes = ref.watch(selectedCoachingTypesProvider);
    final selectedMonths = ref.watch(selectedCoachMonthsProvider);
    final selectedSlots = ref.watch(selectedCoachTimeSlotsProvider);

    // Primary single parameters for fallback availability API query
    final primaryType =
        selectedTypes.isNotEmpty ? selectedTypes.first : CoachingType.oneToOne;
    final primaryDate =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-01';

    final availabilityAsync = ref.watch(coachAvailabilityProvider((
      coachId: widget.coachId,
      date: primaryDate,
      coachingType: primaryType,
    )));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Book Coaching Sessions')),
      ),
      body: coachAsync.when(
        data: (coach) {
          if (coach == null) {
            return Center(child: Text(context.tr('Coach not found.')));
          }

          // Find pricing plan for selected type or fallback
          final plan = coach.pricingPlans.firstWhere(
            (p) => p.coachingType == primaryType,
            orElse: () => coach.pricingPlans.first,
          );

          // Calculate Month-Wise Total Price & Bundle Discounts
          final slotsCount = selectedSlots.isEmpty ? 1 : selectedSlots.length;
          final monthsCount =
              selectedMonths.isEmpty ? 1 : selectedMonths.length;
          final monthlyBasePerSlot = (plan.priceInPaise / 100).toInt();
          final grossTotal = monthlyBasePerSlot * slotsCount * monthsCount;
          final discountPercent = monthsCount >= 6
              ? 15
              : monthsCount >= 3
                  ? 10
                  : 0;
          final discountAmount = (grossTotal * discountPercent / 100).toInt();
          final netTotal = grossTotal - discountAmount;

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Coach Profile Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.primary.withAlpha(40), width: 1),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primary.withAlpha(20),
                        foregroundImage: NetworkImage(coach.profileImage),
                        onForegroundImageError: (_, __) {},
                        child: const Icon(Icons.sports_rounded,
                            color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    coach.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.h3
                                        .copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (coach.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified_rounded,
                                      color: Color(0xFF16A34A), size: 18),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${coach.sports.join(", ")} • ⭐ ${coach.rating} (${coach.reviewCount} reviews)',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall
                                  .copyWith(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 1. Select Coaching Format
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(context.tr('Step 1: Select Format'),
                        style: AppTypography.h3
                            .copyWith(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        context.tr('{length} Selected', {'length': '${selectedTypes.length}'}),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CoachingType.values.map((type) {
                    final isSelected = selectedTypes.contains(type);

                    return FilterChip(
                      showCheckmark: isSelected,
                      label: Text(context.tr(type.displayName)),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: theme.cardTheme.color,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : null,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        final currentSet =
                            Set<CoachingType>.from(ref.read(selectedCoachingTypesProvider));
                        if (val) {
                          currentSet.add(type);
                        } else {
                          if (currentSet.length > 1) {
                            currentSet.remove(type);
                          }
                        }
                        ref.read(selectedCoachingTypesProvider.notifier).state =
                            currentSet;
                        ref.read(selectedCoachingTypeProvider.notifier).state =
                            currentSet.first;
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // 2. Select Month (Extended Coaching Membership)
                AppMonthStrip(
                  selectedMonths: selectedMonths,
                  onMonthsChanged: (months) {
                    ref.read(selectedCoachMonthsProvider.notifier).state =
                        months;
                  },
                ),
                const SizedBox(height: 22),

                // 3. Available Time Slots Grid
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('Available Practice Slots'),
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.h3
                                  .copyWith(fontWeight: FontWeight.bold)),
                          if (selectedSlots.isNotEmpty)
                            Text(
                              context.tr('{length} slot(s) selected', {'length': '${selectedSlots.length}'}),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2563EB),
                              ),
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
                        _buildLegendItem(const Color(0xFFEF4444), 'Booked'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                availabilityAsync.when(
                  data: (slots) {
                    if (slots.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: Center(
                          child: Text(context.tr('No slots available for selected month.')),
                        ),
                      );
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 2.1,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: slots.length,
                      itemBuilder: (context, index) {
                        final slot = slots[index];
                        final isSelected =
                            selectedSlots.any((s) => s.id == slot.id);
                        final isBooked = slot.status.name == 'booked';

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
                          borderColor =
                              const Color(0xFF22C55E); // Green border
                          textColor =
                              theme.brightness == Brightness.dark
                                  ? Colors.white
                                  : AppColors.textPrimary;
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
                                  final currentSet = Set<TimeSlot>.from(
                                      ref.read(selectedCoachTimeSlotsProvider));
                                  if (isSelected) {
                                    currentSet
                                        .removeWhere((s) => s.id == slot.id);
                                  } else {
                                    currentSet.add(slot);
                                  }
                                  ref
                                      .read(selectedCoachTimeSlotsProvider
                                          .notifier)
                                      .state = currentSet;
                                  ref
                                      .read(selectedCoachTimeSlotProvider
                                          .notifier)
                                      .state = currentSet.isNotEmpty
                                      ? currentSet.first
                                      : null;
                                },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: borderColor, width: 1.5),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  slot.startTime,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isBooked
                                      ? context.tr('BOOKED')
                                      : context.tr('₹{toInt}/mo', {'toInt': '${(slot.priceInPaise / 100).toInt()}'}),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: isBooked
                                        ? FontWeight.w900
                                        : FontWeight.bold,
                                    color: subTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, __) => Text(context.tr('Error loading slots: {err}', {'err': '$err'})),
                ),
                const SizedBox(height: 22),

                // Location Notes (for Home Visit / Academy)
                if (selectedTypes.any((t) =>
                    t == CoachingType.homeVisit ||
                    t == CoachingType.academy)) ...[
                  Text(context.tr('Location Details / Address Notes'),
                      style: AppTypography.h3
                          .copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: _locationNotesController,
                    decoration: InputDecoration(
                      hintText:
                          context.tr('Enter full residential address or preferred court area...'),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Multi-Month Fee Breakdown Card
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
                          Text(context.tr('Coaching Fee ({monthsCount} Month(s) - {slotsCount} Slot(s))', {'monthsCount': '$monthsCount', 'slotsCount': '$slotsCount'}),
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary)),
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
                                context.tr('Multi-Month Discount ({discountPercent}% Bundle OFF)', {'discountPercent': '$discountPercent'}),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Extra Charges'),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                          Text(context.tr('₹0 (Free)'),
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Estimated Month-Wise Total'),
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

                // Continue to Checkout Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (selectedSlots.isEmpty || _isReserving)
                        ? null
                        : () async {
                            setState(() => _isReserving = true);
                            final bookingRepo =
                                ref.read(coachBookingRepositoryProvider);

                            final firstSlot = selectedSlots.first;

                            // 1. Reserve temporary slot hold
                            final reservation =
                                await bookingRepo.reserveCoachSlot(
                              coachId: coach.id,
                              userId: 'current_user',
                              date: primaryDate,
                              startTime: firstSlot.startTime,
                              endTime: firstSlot.endTime,
                            );

                            ref
                                .read(
                                    activeCoachSlotReservationProvider.notifier)
                                .state = reservation;

                            if (mounted) {
                              setState(() => _isReserving = false);
                              context.push(
                                '/coach/${coach.id}/book/summary',
                                extra: {
                                  'coach': coach,
                                  'pricingPlan': plan,
                                  'date': primaryDate,
                                  'slot': firstSlot,
                                  'selectedSlotsCount': selectedSlots.length,
                                  'selectedMonthsCount': monthsCount,
                                  'totalPrice': netTotal,
                                  'locationNotes':
                                      _locationNotesController.text,
                                },
                              );
                            }
                          },
                    child: _isReserving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(
                            selectedSlots.isEmpty
                                ? context.tr('Select at least 1 Practice Slot')
                                : context.tr('PROCEED TO SUMMARY ({monthsCount} Month(s) - ₹{netTotal})', {'monthsCount': '$monthsCount', 'netTotal': '$netTotal'}),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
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

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
