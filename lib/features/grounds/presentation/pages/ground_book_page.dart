import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../domain/entities/bookable_resource.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/entities/venue_equipment.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../providers/ground_providers.dart';
import '../widgets/slot_selection_widget.dart';

import '../../../../core/localization/app_localizations.dart';

class GroundBookPage extends ConsumerStatefulWidget {
  final String groundId;

  const GroundBookPage({super.key, required this.groundId});

  @override
  ConsumerState<GroundBookPage> createState() => _GroundBookPageState();
}

class _GroundBookPageState extends ConsumerState<GroundBookPage> {
  BookableResource? _selectedResource;
  final List<TimeSlot> _selectedSlots = [];
  final Map<String, List<TimeSlot>> _dateSlotsMap = {};
  final List<VenueEquipment> _selectedEquipments = [];
  bool _isReserving = false;

  int _slotStartMinutes(String time) {
    final m = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)?', caseSensitive: false)
        .firstMatch(time.trim());
    if (m == null) return 0;
    var h = int.parse(m.group(1)!);
    final min = int.parse(m.group(2)!);
    final ampm = m.group(3)?.toUpperCase();
    if (ampm == 'PM' && h < 12) h += 12;
    if (ampm == 'AM' && h == 12) h = 0;
    return h * 60 + min;
  }

  @override
  Widget build(BuildContext context) {
    final venueAsync = ref.watch(venueDetailsProvider(widget.groundId));
    final resourcesAsync = ref.watch(venueResourcesProvider(widget.groundId));
    final equipmentsAsync = ref.watch(venueEquipmentsProvider(widget.groundId));
    final selectedDate = ref.watch(selectedBookingDateProvider);
    final selectedDates = ref.watch(selectedBookingDatesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/grounds'),
        title: Text(context.tr('Select Court & Time Slot')),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_rounded),
            tooltip: context.tr('Home'),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: venueAsync.when(
        data: (venue) {
          if (venue == null) {
            return Center(child: Text(context.tr('Venue not found')));
          }

          return resourcesAsync.when(
            data: (resources) {
              if (resources.isEmpty) {
                return Center(
                    child: Text(context.tr(
                        'No bookable courts/grounds found for this venue.')));
              }

              // Default select first resource if null
              _selectedResource ??= resources.first;

              final availabilityAsync = ref.watch(
                multiDateResourceAvailabilityProvider((
                  resourceId: _selectedResource!.id,
                  dates:
                      selectedDates.isNotEmpty ? selectedDates : [selectedDate],
                )),
              );

              return SingleChildScrollView(
                padding: AppSpacing.insetAllMd,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Venue Cover Image Banner
                    if (venue.coverImage.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 150,
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceContainerHigh,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                venue.coverImage,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.sports_soccer_rounded,
                                      size: 48, color: AppColors.textSecondary),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.65),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                left: 12,
                                right: 12,
                                child: Text(
                                  venue.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Venue Header Info
                    Text(venue.name,
                        style: AppTypography.h2
                            .copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    if (venue.formattedAddress.isNotEmpty) ...[
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              venue.formattedAddress,
                              style: AppTypography.caption
                                  .copyWith(color: AppColors.textSecondary),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        // Ground Type Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: AppColors.primary.withAlpha(60)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(venue.groundTypeIcon,
                                  style: const TextStyle(fontSize: 12)),
                              const SizedBox(width: 4),
                              Text(
                                venue.groundTypeDisplayName,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Indoor / Outdoor
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: venue.isIndoor
                                ? Colors.purple.withAlpha(20)
                                : Colors.teal.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: venue.isIndoor
                                  ? Colors.purple.withAlpha(60)
                                  : Colors.teal.withAlpha(60),
                            ),
                          ),
                          child: Text(
                            venue.environmentName,
                            style: AppTypography.caption.copyWith(
                              color:
                                  venue.isIndoor ? Colors.purple : Colors.teal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        // Ground Area / Dimensions Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade900.withAlpha(25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: Colors.amber.shade800.withAlpha(80)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.aspect_ratio_rounded,
                                  size: 13, color: Colors.amber),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  context.tr('Area: {groundAreaText}', {
                                    'groundAreaText': venue.groundAreaText
                                  }),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: Colors.amber.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            context.tr(
                                'Ground Booking Hours: {bookingHoursText}', {
                              'bookingHoursText': venue.bookingHoursText
                            }),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.lg),

                    // 1. Select Bookable Resource (Court / Field / Arena)
                    Text(context.tr('1. Select Court / Ground'),
                        style: AppTypography.h3
                            .copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: AppSpacing.xs),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: resources.map((res) {
                          final isSelected = _selectedResource?.id == res.id;
                          final priceText =
                              GroundBookingPriceCalculator.formatPaiseToRupees(
                                  res.hourlyPriceInPaise);
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(res.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                      context.tr(
                                          '{toUpperCase} • {priceText}/hr', {
                                        'toUpperCase':
                                            '${res.sportId.toUpperCase()}',
                                        'priceText': '$priceText'
                                      }),
                                      style: const TextStyle(fontSize: 10)),
                                ],
                              ),
                              selected: isSelected,
                              onSelected: (val) {
                                if (val) {
                                  setState(() {
                                    _selectedResource = res;
                                    _selectedSlots.clear();
                                  });
                                  ref.invalidate(
                                      multiDateResourceAvailabilityProvider);
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // 2. Date & Multi-Time Slot Selection
                    availabilityAsync.when(
                      data: (slots) {
                        return SlotSelectionWidget(
                          slots: slots,
                          selectedSlots: _selectedSlots,
                          selectedDate: selectedDate,
                          selectedDates: selectedDates,
                          onDateSelected: (newDate) {
                            if (_selectedSlots.isNotEmpty) {
                              _dateSlotsMap[selectedDate] =
                                  List<TimeSlot>.from(_selectedSlots);
                            }
                            ref
                                .read(selectedBookingDateProvider.notifier)
                                .state = newDate;
                            setState(() {
                              _selectedSlots.clear();
                              if (_dateSlotsMap.containsKey(newDate)) {
                                _selectedSlots.addAll(_dateSlotsMap[newDate]!);
                              }
                            });
                          },
                          onDatesSelected: (newDatesList) {
                            ref
                                .read(selectedBookingDatesProvider.notifier)
                                .state = newDatesList;
                            if (newDatesList.isNotEmpty) {
                              final newFirstDate = newDatesList.first;
                              ref
                                  .read(selectedBookingDateProvider.notifier)
                                  .state = newFirstDate;
                              setState(() {
                                _selectedSlots.clear();
                                if (_dateSlotsMap.containsKey(newFirstDate)) {
                                  _selectedSlots
                                      .addAll(_dateSlotsMap[newFirstDate]!);
                                }
                              });
                            }
                          },
                          onSlotsChanged: (newSlots) {
                            setState(() {
                              _selectedSlots.clear();
                              _selectedSlots.addAll(newSlots);
                              _dateSlotsMap[selectedDate] =
                                  List<TimeSlot>.from(_selectedSlots);
                            });
                          },
                          onSlotToggled: (slot) {
                            setState(() {
                              if (_selectedSlots.any((s) => s.id == slot.id)) {
                                _selectedSlots
                                    .removeWhere((s) => s.id == slot.id);
                              } else {
                                _selectedSlots.add(slot);
                              }
                              _dateSlotsMap[selectedDate] =
                                  List<TimeSlot>.from(_selectedSlots);
                            });
                          },
                          onRefreshAvailability: () {
                            ref.invalidate(
                                multiDateResourceAvailabilityProvider);
                          },
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, __) => Text(AppErrorView.friendlyMessage(err)),
                    ),
                    const Divider(height: AppSpacing.lg),

                    // 3. Optional Equipment Rental Checklist
                    equipmentsAsync.when(
                      data: (equipments) {
                        if (equipments.isEmpty) return const SizedBox();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.tr('3. Optional Equipment Rental'),
                                style: AppTypography.h3
                                    .copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: AppSpacing.xs),
                            ...equipments.map((eq) {
                              final isChecked =
                                  _selectedEquipments.any((e) => e.id == eq.id);
                              final eqPrice = GroundBookingPriceCalculator
                                  .formatPaiseToRupees(
                                      eq.pricePerSessionInPaise);
                              return CheckboxListTile(
                                value: isChecked,
                                title: Text(eq.name),
                                subtitle: Text(context.tr('{eqPrice} / session',
                                    {'eqPrice': '$eqPrice'})),
                                onChanged: (val) {
                                  setState(() {
                                    if (val == true) {
                                      _selectedEquipments.add(eq);
                                    } else {
                                      _selectedEquipments
                                          .removeWhere((e) => e.id == eq.id);
                                    }
                                  });
                                },
                              );
                            }),
                            const Divider(height: AppSpacing.lg),
                          ],
                        );
                      },
                      loading: () => const SizedBox(),
                      error: (_, __) => const SizedBox(),
                    ),

                    // Combined Price Summary Preview
                    if (_selectedSlots.isNotEmpty) ...[
                      Builder(builder: (context) {
                        final datesCount =
                            selectedDates.isNotEmpty ? selectedDates.length : 1;
                        final totalSlotsPaise = _selectedSlots.fold(
                                0, (sum, s) => sum + s.priceInPaise) *
                            datesCount;
                        final eqTotalPaise = _selectedEquipments.fold(
                                0,
                                (sum, item) =>
                                    sum + item.pricePerSessionInPaise) *
                            datesCount;
                        final breakdown =
                            GroundBookingPriceCalculator.calculateBreakdown(
                          baseSlotPriceInPaise: totalSlotsPaise,
                          equipmentFeeInPaise: eqTotalPaise,
                        );

                        return Container(
                          padding: AppSpacing.insetAllMd,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      context.tr('Estimated Total'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Chip(
                                    visualDensity: VisualDensity.compact,
                                    label: Text(
                                      context.tr(
                                          '{length} Slot(s) x {datesCount} Date(s)',
                                          {
                                            'length':
                                                '${_selectedSlots.length}',
                                            'datesCount': '$datesCount'
                                          }),
                                      style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                                    backgroundColor: const Color(0xFF2563EB),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    breakdown.totalRupees,
                                    style: AppTypography.h1.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      context.tr('No extra fees or GST'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.right,
                                      style: AppTypography.caption.copyWith(
                                          color: AppColors.textSecondary),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Action Button: Continue to Summary
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: (_selectedSlots.isNotEmpty && !_isReserving)
                            ? () async {
                                setState(() => _isReserving = true);
                                try {
                                  final bookingRepo =
                                      ref.read(groundBookingRepositoryProvider);
                                  final sortedSelected =
                                      List<TimeSlot>.from(_selectedSlots)
                                        ..sort((a, b) =>
                                            _slotStartMinutes(a.startTime)
                                                .compareTo(_slotStartMinutes(
                                                    b.startTime)));
                                  final firstSlot = sortedSelected.first;
                                  final lastSlot = sortedSelected.last;
                                  final activeDates = selectedDates.isNotEmpty
                                      ? selectedDates
                                      : [selectedDate];
                                  final reservationSlots =
                                      activeDates.map((date) {
                                    final rawSlots =
                                        _dateSlotsMap[date]?.isNotEmpty == true
                                            ? _dateSlotsMap[date]!
                                            : sortedSelected;
                                    final slots = List<TimeSlot>.from(rawSlots)
                                      ..sort((a, b) =>
                                          _slotStartMinutes(a.startTime)
                                              .compareTo(_slotStartMinutes(
                                                  b.startTime)));
                                    return {
                                      'bookingDate': date,
                                      'startTime': slots.first.startTime,
                                      'endTime': slots.last.endTime,
                                    };
                                  }).toList();

                                  final reservation =
                                      await bookingRepo.reserveSlot(
                                    userId: 'current_user',
                                    venueId: venue.id,
                                    resourceId: _selectedResource!.id,
                                    date: selectedDate,
                                    startTime: firstSlot.startTime,
                                    endTime: lastSlot.endTime,
                                    dateSlots: reservationSlots,
                                  );

                                  // Update state providers
                                  ref
                                      .read(selectedResourceProvider.notifier)
                                      .state = _selectedResource;
                                  ref
                                      .read(selectedTimeSlotProvider.notifier)
                                      .state = firstSlot;
                                  ref
                                      .read(activeSlotReservationProvider
                                          .notifier)
                                      .state = reservation;
                                  ref
                                      .read(selectedEquipmentsProvider.notifier)
                                      .state = _selectedEquipments;

                                  _dateSlotsMap.removeWhere(
                                      (k, _) => !activeDates.contains(k));
                                  for (final d in activeDates) {
                                    if (!_dateSlotsMap.containsKey(d) ||
                                        _dateSlotsMap[d]!.isEmpty) {
                                      _dateSlotsMap[d] =
                                          List<TimeSlot>.from(_selectedSlots);
                                    }
                                  }
                                  ref
                                          .read(selectedDateSlotsMapProvider
                                              .notifier)
                                          .state =
                                      Map<String, List<TimeSlot>>.from(
                                          _dateSlotsMap);

                                  if (!context.mounted) return;
                                  context
                                      .push('/ground/${venue.id}/book/summary');
                                } catch (e) {
                                  ref.invalidate(
                                      multiDateResourceAvailabilityProvider);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        AppErrorView.friendlyMessage(e),
                                      ),
                                    ),
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() => _isReserving = false);
                                  }
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isReserving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                _selectedSlots.isEmpty
                                    ? context.tr('Select Slots to Proceed')
                                    : context.tr(
                                        'Proceed to Summary ({length} Slots Selected)',
                                        {
                                            'length': '${_selectedSlots.length}'
                                          }),
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, __) => Center(
                child: Text(context
                    .tr('Error loading courts: {err}', {'err': '$err'}))),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, __) => Center(
            child: Text(
                context.tr('Error loading venue: {err}', {'err': '$err'}))),
      ),
    );
  }
}
