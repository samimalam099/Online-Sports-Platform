import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/coach_booking_price_calculator.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';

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
    final coachAsync = ref.watch(coachDetailsProvider(widget.coachId));
    final selectedType = ref.watch(selectedCoachingTypeProvider);
    final selectedDate = ref.watch(selectedCoachDateProvider);
    final selectedSlot = ref.watch(selectedCoachTimeSlotProvider);

    final availabilityAsync = ref.watch(coachAvailabilityProvider((
      coachId: widget.coachId,
      date: selectedDate,
      coachingType: selectedType,
    )));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Coach Session'),
      ),
      body: coachAsync.when(
        data: (coach) {
          if (coach == null) {
            return const Center(child: Text('Coach not found.'));
          }

          // Find pricing plan for selected type or fallback to first
          final plan = coach.pricingPlans.firstWhere(
            (p) => p.coachingType == selectedType,
            orElse: () => coach.pricingPlans.first,
          );

          final breakdown = CoachBookingPriceCalculator.calculateBreakdown(
            basePriceInPaise: plan.priceInPaise,
          );

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Coach Summary Card
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage(coach.profileImage),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(coach.name,
                              style: AppTypography.h3
                                  .copyWith(fontWeight: FontWeight.bold)),
                          Text('${coach.sports.join(', ').toUpperCase()} COACH',
                              style: AppTypography.bodySmall
                                  .copyWith(color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.lg),

                // 1. Select Coaching Type
                Text('1. Select Coaching Type',
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: coach.coachingTypes.map((type) {
                    final isSelected = selectedType == type;
                    return ChoiceChip(
                      label: Text(type.displayName),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) {
                          ref
                              .read(selectedCoachingTypeProvider.notifier)
                              .state = type;
                          ref
                              .read(selectedCoachTimeSlotProvider.notifier)
                              .state = null;
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),

                // 2. Select Date
                Text('2. Select Date',
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  height: 64,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    itemBuilder: (context, index) {
                      final dateObj = DateTime.now().add(Duration(days: index));
                      final dateStr =
                          '${dateObj.year}-${dateObj.month.toString().padLeft(2, '0')}-${dateObj.day.toString().padLeft(2, '0')}';
                      final isSelected = selectedDate == dateStr;

                      final dayName = index == 0
                          ? 'Today'
                          : index == 1
                              ? 'Tomorrow'
                              : '${dateObj.day}/${dateObj.month}';

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          label: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(dayName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12)),
                              Text(dateStr,
                                  style: const TextStyle(fontSize: 10)),
                            ],
                          ),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) {
                              ref
                                  .read(selectedCoachDateProvider.notifier)
                                  .state = dateStr;
                              ref
                                  .read(selectedCoachTimeSlotProvider.notifier)
                                  .state = null;
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // 3. Select Time Slot
                Text('3. Select Time Slot',
                    style:
                        AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.xs),
                availabilityAsync.when(
                  data: (slots) {
                    if (slots.isEmpty) {
                      return const Text('No availability on selected date.');
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 2.5,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: slots.length,
                      itemBuilder: (context, index) {
                        final slot = slots[index];
                        final isSelected = selectedSlot?.id == slot.id;
                        final isBooked = slot.status.name == 'booked';

                        return ChoiceChip(
                          label: Text(
                            '${slot.startTime}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isBooked ? AppColors.lightTextMuted : null,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: isBooked
                              ? null
                              : (val) {
                                  if (val) {
                                    ref
                                        .read(selectedCoachTimeSlotProvider
                                            .notifier)
                                        .state = slot;
                                  }
                                },
                        );
                      },
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (err, __) => Text('Error loading slots: $err'),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Location Notes (for Home Visit / Academy)
                if (selectedType == CoachingType.homeVisit ||
                    selectedType == CoachingType.academy) ...[
                  Text('Location Details / Notes',
                      style: AppTypography.h3
                          .copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: _locationNotesController,
                    decoration: const InputDecoration(
                      hintText:
                          'Enter full residential address or preferred court area...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Price Preview Card
                Container(
                  padding: AppSpacing.insetAllMd,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Estimated Total',
                              style: TextStyle(fontSize: 12)),
                          Text(breakdown.totalRupees,
                              style: AppTypography.h2.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary)),
                        ],
                      ),
                      const Text('Includes GST & Platform Fee',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Continue to Checkout Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: (selectedSlot == null || _isReserving)
                        ? null
                        : () async {
                            setState(() => _isReserving = true);
                            final bookingRepo =
                                ref.read(coachBookingRepositoryProvider);

                            // 1. Reserve temporary slot hold
                            final reservation =
                                await bookingRepo.reserveCoachSlot(
                              coachId: coach.id,
                              userId: 'current_user',
                              date: selectedDate,
                              startTime: selectedSlot.startTime,
                              endTime: selectedSlot.endTime,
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
                                  'date': selectedDate,
                                  'slot': selectedSlot,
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
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Proceed to Summary',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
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
}
