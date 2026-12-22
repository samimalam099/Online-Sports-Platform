import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../../../core/widgets/app_calendar_strip.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/time_slot.dart';

import '../../../../core/localization/app_localizations.dart';
class SlotSelectionWidget extends StatefulWidget {
  final List<TimeSlot> slots;
  final List<TimeSlot> selectedSlots;
  final ValueChanged<TimeSlot> onSlotToggled;
  final ValueChanged<List<TimeSlot>>? onSlotsChanged;
  final String selectedDate;
  final List<String> selectedDates;
  final ValueChanged<String> onDateSelected;
  final ValueChanged<List<String>> onDatesSelected;
  final VoidCallback? onRefreshAvailability;

  const SlotSelectionWidget({
    super.key,
    required this.slots,
    required this.selectedSlots,
    required this.onSlotToggled,
    this.onSlotsChanged,
    required this.selectedDate,
    required this.selectedDates,
    required this.onDateSelected,
    required this.onDatesSelected,
    this.onRefreshAvailability,
  });

  @override
  State<SlotSelectionWidget> createState() => _SlotSelectionWidgetState();
}

class _SlotSelectionWidgetState extends State<SlotSelectionWidget> {
  // Target duration in hours: 1, 2, 3, 4, or -1 for Custom
  int _selectedDuration = 1;
  RangeValues? _sliderValues;
  String? _conflictWarning;

  @override
  void initState() {
    super.initState();
    _syncStateFromSelection();
  }

  @override
  void didUpdateWidget(covariant SlotSelectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedSlots != widget.selectedSlots ||
        oldWidget.slots != widget.slots ||
        oldWidget.selectedDate != widget.selectedDate) {
      _syncStateFromSelection();
    }
  }

  int _parseMins(String timeStr) {
    if (timeStr.isEmpty) return 0;
    final s = timeStr.trim().toUpperCase();
    final isPM = s.endsWith('PM');
    final isAM = s.endsWith('AM');
    final clean = s.replaceAll(RegExp(r'(AM|PM)'), '').trim();
    final parts = clean.split(':');
    int hours = int.tryParse(parts[0]) ?? 0;
    final minutes = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    if (isPM && hours < 12) hours += 12;
    if (isAM && hours == 12) hours = 0;
    return hours * 60 + minutes;
  }

  String _formatTime12H(String timeStr) {
    final mins = _parseMins(timeStr);
    final h = mins ~/ 60;
    final m = mins % 60;
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }

  String _formatHourDouble(double hourVal) {
    final totalMins = (hourVal * 60).round();
    final h = totalMins ~/ 60;
    final m = totalMins % 60;
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }

  void _syncStateFromSelection() {
    if (widget.slots.isEmpty) {
      _sliderValues = null;
      return;
    }

    final earliestMins = _parseMins(widget.slots.first.startTime);
    final latestMins = _parseMins(widget.slots.last.endTime);
    final minH = earliestMins / 60.0;
    final maxH = latestMins / 60.0;

    if (widget.selectedSlots.isNotEmpty) {
      final sMins = _parseMins(widget.selectedSlots.first.startTime);
      final eMins = _parseMins(widget.selectedSlots.last.endTime);
      final sH = (sMins / 60.0).clamp(minH, maxH);
      final eH = (eMins / 60.0).clamp(minH, maxH);
      _sliderValues = RangeValues(sH, eH <= sH ? sH + 1.0 : eH);

      final count = widget.selectedSlots.length;
      if (count >= 1 && count <= 4) {
        _selectedDuration = count;
      } else {
        _selectedDuration = -1; // Custom
      }
    } else {
      // Default to initial window: prefer first AVAILABLE slot
      final firstAvail = widget.slots.firstWhere(
        (s) => s.status == SlotStatus.available,
        orElse: () => widget.slots.first,
      );
      final sMins = _parseMins(firstAvail.startTime);
      final target = _selectedDuration > 0 ? _selectedDuration : 1;
      final startH = (sMins / 60.0).clamp(minH, maxH);
      final defaultEnd = (startH + target).clamp(minH, maxH);
      _sliderValues = RangeValues(startH, defaultEnd <= startH ? startH + 1.0 : defaultEnd);
    }
  }

  void _applySelectedSlots(List<TimeSlot> newSlots) {
    setState(() => _conflictWarning = null);
    if (widget.onSlotsChanged != null) {
      widget.onSlotsChanged!(newSlots);
    } else {
      // Fallback: toggle one by one
      final toRemove = widget.selectedSlots.where((s) => !newSlots.any((ns) => ns.id == s.id)).toList();
      for (final s in toRemove) {
        widget.onSlotToggled(s);
      }
      final toAdd = newSlots.where((s) => !widget.selectedSlots.any((os) => os.id == s.id)).toList();
      for (final s in toAdd) {
        widget.onSlotToggled(s);
      }
    }
  }

  void _onDurationChipSelected(int durationHours) {
    setState(() {
      _selectedDuration = durationHours;
      _conflictWarning = null;
    });

    if (durationHours == -1) {
      // Custom mode: keep current selection as-is
      return;
    }

    if (widget.slots.isEmpty) return;

    // If slots are already selected, adjust duration starting from first selected slot
    if (widget.selectedSlots.isNotEmpty) {
      final firstSlot = widget.selectedSlots.first;
      final startIndex = widget.slots.indexWhere((s) => s.id == firstSlot.id);
      if (startIndex != -1) {
        if (startIndex + durationHours <= widget.slots.length) {
          final candidate = widget.slots.sublist(startIndex, startIndex + durationHours);
          final bookedIndex = candidate.indexWhere((s) => s.status != SlotStatus.available);
          if (bookedIndex != -1) {
            final isRealBooked = candidate[bookedIndex].status == SlotStatus.booked;
            setState(() {
              _conflictWarning = isRealBooked
                  ? 'Cannot book $durationHours hours: Slot ${candidate[bookedIndex].startTime} is booked.'
                  : 'Cannot book $durationHours hours: Slot ${candidate[bookedIndex].startTime} has already passed.';
            });
            return;
          }
          _applySelectedSlots(candidate);
        } else {
          setState(() {
            _conflictWarning = 'Requested $durationHours hours exceeds ground operating hours.';
          });
        }
      }
    } else {
      // Find the first available slot and preselect target duration
      final firstAvailIdx = widget.slots.indexWhere((s) => s.status == SlotStatus.available);
      if (firstAvailIdx != -1 && firstAvailIdx + durationHours <= widget.slots.length) {
        final candidate = widget.slots.sublist(firstAvailIdx, firstAvailIdx + durationHours);
        if (!candidate.any((s) => s.status != SlotStatus.available)) {
          _applySelectedSlots(candidate);
        }
      }
    }
  }

  void _onSliderChanged(RangeValues values) {
    if (widget.slots.isEmpty) return;

    final startH = values.start.round();
    var endH = values.end.round();
    if (endH <= startH) endH = startH + 1;

    setState(() {
      _sliderValues = RangeValues(startH.toDouble(), endH.toDouble());
    });

    // Find all slots matching this range
    final matched = widget.slots.where((s) {
      final sH = (_parseMins(s.startTime) / 60.0).round();
      final eH = (_parseMins(s.endTime) / 60.0).round();
      return sH >= startH && eH <= endH;
    }).toList();

    if (matched.isEmpty) return;

    final bookedSlot = matched.firstWhere(
      (s) => s.status != SlotStatus.available,
      orElse: () => matched.first,
    );

    if (bookedSlot.status != SlotStatus.available) {
      final isRealBooked = bookedSlot.status == SlotStatus.booked;
      setState(() {
        _conflictWarning = isRealBooked
            ? 'Range ($startH:00 - $endH:00) contains booked slot (${bookedSlot.startTime}). Please choose another range.'
            : 'Range ($startH:00 - $endH:00) contains closed/past slot (${bookedSlot.startTime}). Please choose another range.';
      });
      return;
    }

    final duration = matched.length;
    _selectedDuration = (duration >= 1 && duration <= 4) ? duration : -1;
    _applySelectedSlots(matched);
  }

  void _onSlotCardTapped(TimeSlot slot) {
    if (slot.status != SlotStatus.available) {
      final isRealBooked = slot.status == SlotStatus.booked;
      setState(() {
        _conflictWarning = isRealBooked
            ? 'Slot ${slot.startTime} – ${slot.endTime} is already booked.'
            : 'Slot ${slot.startTime} – ${slot.endTime} has already passed for today.';
      });
      return;
    }

    setState(() => _conflictWarning = null);

    if (widget.selectedSlots.isEmpty) {
      // Start fresh selection
      final target = _selectedDuration > 0 ? _selectedDuration : 1;
      final idx = widget.slots.indexWhere((s) => s.id == slot.id);
      if (idx != -1 && target > 1 && idx + target <= widget.slots.length) {
        final candidate = widget.slots.sublist(idx, idx + target);
        if (!candidate.any((s) => s.status != SlotStatus.available)) {
          _applySelectedSlots(candidate);
          return;
        }
      }
      _applySelectedSlots([slot]);
      return;
    }

    final current = List<TimeSlot>.from(widget.selectedSlots);
    final isAlreadySelected = current.any((s) => s.id == slot.id);

    if (isAlreadySelected) {
      if (current.length == 1) {
        _applySelectedSlots([]);
      } else if (current.first.id == slot.id) {
        current.removeAt(0);
        _applySelectedSlots(current);
      } else if (current.last.id == slot.id) {
        current.removeLast();
        _applySelectedSlots(current);
      } else {
        // Tapped in the middle: shrink range up to tapped slot
        final idxInSel = current.indexWhere((s) => s.id == slot.id);
        _applySelectedSlots(current.sublist(0, idxInSel + 1));
      }
      return;
    }

    // Expanding selection or picking new range
    final firstSlot = current.first;
    final lastSlot = current.last;
    final slotStartMins = _parseMins(slot.startTime);
    final slotEndMins = _parseMins(slot.endTime);
    final currentStartMins = _parseMins(firstSlot.startTime);
    final currentEndMins = _parseMins(lastSlot.endTime);

    // Consecutive right expansion
    if (slotStartMins == currentEndMins) {
      current.add(slot);
      _applySelectedSlots(current);
      return;
    }

    // Consecutive left expansion
    if (slotEndMins == currentStartMins) {
      current.insert(0, slot);
      _applySelectedSlots(current);
      return;
    }

    // Non-adjacent tap: check if user wants to span range from current.first to tapped slot
    final startIdx = widget.slots.indexWhere((s) => s.id == firstSlot.id);
    final tapIdx = widget.slots.indexWhere((s) => s.id == slot.id);

    if (startIdx != -1 && tapIdx != -1 && tapIdx > startIdx) {
      final span = widget.slots.sublist(startIdx, tapIdx + 1);
      final hasBooked = span.any((s) => s.status != SlotStatus.available);
      if (!hasBooked) {
        _applySelectedSlots(span);
        return;
      }
    }

    // Otherwise start fresh selection from this slot
    _applySelectedSlots([slot]);
  }

  String _formatDateLabel(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime _parseSelectedDate() {
    try {
      final parts = widget.selectedDate.split('-');
      if (parts.length == 3) {
        return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      }
    } catch (_) {}
    return DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const Color selectedBlue = Color(0xFF2563EB);
    const Color bookedRed = Color(0xFFEF4444);
    final Color availableBg = isDark ? AppColors.darkSurfaceVariant : Colors.white;

    final currentDt = _parseSelectedDate();
    final currentDtList = widget.selectedDates.isNotEmpty
        ? widget.selectedDates.map((dStr) {
            try {
              final p = dStr.split('-');
              return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
            } catch (_) {
              return currentDt;
            }
          }).toList()
        : [currentDt];

    // Compute slider min/max hours
    final earliestMins = widget.slots.isNotEmpty ? _parseMins(widget.slots.first.startTime) : 360;
    final latestMins = widget.slots.isNotEmpty ? _parseMins(widget.slots.last.endTime) : 1380;
    final minH = earliestMins / 60.0;
    final maxH = latestMins / 60.0;
    final divisions = (maxH - minH).toInt().clamp(1, 48);

    // Formatted current range readout
    String rangeReadoutText;
    if (widget.selectedSlots.isNotEmpty) {
      final startFmt = _formatTime12H(widget.selectedSlots.first.startTime);
      final endFmt = _formatTime12H(widget.selectedSlots.last.endTime);
      final durHrs = widget.selectedSlots.length;
      rangeReadoutText = '$startFmt – $endFmt ($durHrs ${durHrs == 1 ? "Hour" : "Hours"})';
    } else if (_sliderValues != null) {
      final startFmt = _formatHourDouble(_sliderValues!.start);
      final endFmt = _formatHourDouble(_sliderValues!.end);
      final dur = (_sliderValues!.end - _sliderValues!.start).round();
      rangeReadoutText = '$startFmt – $endFmt ($dur ${dur == 1 ? "Hour" : "Hours"})';
    } else {
      rangeReadoutText = 'Slide to select time range';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. 30-Day Multi-Date Calendar Strip
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                context.tr('Select Date (1 Month Extended Booking)'),
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            if (widget.selectedDates.length > 1) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: selectedBlue.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: selectedBlue.withAlpha(100)),
                ),
                child: Text(
                  context.tr('{length} Dates Selected', {'length': '${widget.selectedDates.length}'}),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: selectedBlue,
                  ),
                ),
              ),
            ],
            if (widget.onRefreshAvailability != null)
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                tooltip: context.tr('Refresh Availability'),
                onPressed: widget.onRefreshAvailability,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        AppCalendarStrip(
          selectedDate: currentDt,
          selectedDates: currentDtList,
          daysCount: 30,
          onDateSelected: (newDt) {
            widget.onDateSelected(_formatDateLabel(newDt));
          },
          onDatesSelected: (newDtList) {
            widget.onDatesSelected(newDtList.map((dt) => _formatDateLabel(dt)).toList());
          },
        ),
        const SizedBox(height: AppSpacing.md),

        // 2. Flexible Booking Duration Selector
        Text(
          context.tr('Select Booking Duration'),
          style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildDurationChip(label: context.tr('1 Hour'), durationVal: 1, isSelected: _selectedDuration == 1),
              const SizedBox(width: 8),
              _buildDurationChip(label: context.tr('2 Hours'), durationVal: 2, isSelected: _selectedDuration == 2),
              const SizedBox(width: 8),
              _buildDurationChip(label: context.tr('3 Hours'), durationVal: 3, isSelected: _selectedDuration == 3),
              const SizedBox(width: 8),
              _buildDurationChip(label: context.tr('4 Hours'), durationVal: 4, isSelected: _selectedDuration == 4),
              const SizedBox(width: 8),
              _buildDurationChip(
                label: _selectedDuration == -1 && widget.selectedSlots.length > 4
                    ? context.tr('Custom ({length}h)', {'length': '${widget.selectedSlots.length}'})
                    : context.tr('Custom'),
                durationVal: -1,
                isSelected: _selectedDuration == -1,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // 3. "Slide to check availability" Interactive Time-Range Slider Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.tune_rounded, size: 18, color: selectedBlue),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            context.tr('Slide to check availability'),
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: selectedBlue.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: selectedBlue.withAlpha(80)),
                    ),
                    child: Text(
                      rangeReadoutText,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: selectedBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (_sliderValues != null)
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: selectedBlue,
                    inactiveTrackColor: Colors.grey.shade300,
                    thumbColor: selectedBlue,
                    overlayColor: selectedBlue.withAlpha(40),
                    trackHeight: 4.0,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
                    valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
                    valueIndicatorColor: selectedBlue,
                    valueIndicatorTextStyle: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  child: RangeSlider(
                    values: RangeValues(
                      _sliderValues!.start.clamp(minH, maxH),
                      _sliderValues!.end.clamp(minH, maxH),
                    ),
                    min: minH,
                    max: maxH,
                    divisions: divisions,
                    labels: RangeLabels(
                      _formatHourDouble(_sliderValues!.start),
                      _formatHourDouble(_sliderValues!.end),
                    ),
                    onChanged: _onSliderChanged,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatHourDouble(minH),
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary, fontSize: 10),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.tr('Drag handles to check time slot availability'),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary, fontSize: 10),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatHourDouble(maxH),
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary, fontSize: 10),
                    ),
                  ],
                ),
              ),
              if (_conflictWarning != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange.shade900),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _conflictWarning!,
                          style: TextStyle(fontSize: 11, color: Colors.orange.shade900, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // 4. Individual Time Slot Grid Header & Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Available Slots'),
                    style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (widget.selectedSlots.isNotEmpty)
                    Text(
                      context.tr('{length} slot(s) x {length2} date(s)', {'length': '${widget.selectedSlots.length}', 'length2': '${widget.selectedDates.isNotEmpty ? widget.selectedDates.length : 1}'}),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: selectedBlue,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 6,
                runSpacing: 4,
                children: [
                  _buildLegendItem(selectedBlue, 'Selected'),
                  _buildLegendItem(AppColors.success, 'Available'),
                  _buildLegendItem(bookedRed, 'Booked'),
                  _buildLegendItem(const Color(0xFF94A3B8), 'Closed'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // 5. Individual Time Slot Grid
        if (widget.slots.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.0),
            child: Center(
              child: Text(context.tr('No slots available for selected date.')),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: widget.slots.length,
            itemBuilder: (context, index) {
              final slot = widget.slots[index];
              final isSelected = widget.selectedSlots.any((s) => s.id == slot.id);
              final isAvailable = slot.status == SlotStatus.available;
              final isBooked = slot.status == SlotStatus.booked;
              final priceText = GroundBookingPriceCalculator.formatPaiseToRupees(slot.priceInPaise);

              Color bgColor;
              Color borderColor;
              Color textColor;
              Color subTextColor;
              String statusLabel;

              if (isSelected) {
                bgColor = selectedBlue;
                borderColor = selectedBlue;
                textColor = Colors.white;
                subTextColor = Colors.white.withAlpha(230);
                statusLabel = 'SELECTED';
              } else if (isAvailable) {
                bgColor = availableBg;
                borderColor = AppColors.success.withAlpha(160);
                textColor = isDark ? Colors.white : AppColors.textPrimary;
                subTextColor = AppColors.success;
                statusLabel = 'AVAILABLE';
              } else if (isBooked) {
                bgColor = bookedRed;
                borderColor = bookedRed;
                textColor = Colors.white;
                subTextColor = Colors.white.withAlpha(220);
                statusLabel = 'BOOKED';
              } else {
                // Closed / Passed slot (time has passed, NOT booked by anyone)
                bgColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
                borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
                textColor = isDark ? Colors.grey.shade400 : const Color(0xFF64748B);
                subTextColor = isDark ? Colors.grey.shade400 : const Color(0xFF64748B);
                statusLabel = 'CLOSED';
              }

              final displayTime = '${slot.startTime} – ${slot.endTime}';

              return InkWell(
                onTap: () => _onSlotCardTapped(slot),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: borderColor,
                      width: isSelected ? 2.5 : 1.2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: selectedBlue.withAlpha(100),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSelected)
                            const Padding(
                              padding: EdgeInsets.only(right: 3.0),
                              child: Icon(Icons.check_circle_rounded, size: 12, color: Colors.white),
                            ),
                          Flexible(
                            child: Text(
                              displayTime,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                decoration: !isAvailable && !isSelected ? TextDecoration.lineThrough : null,
                              ),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.clip,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              priceText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : (isAvailable
                                        ? AppColors.primary
                                        : (isBooked
                                            ? Colors.white
                                            : (isDark ? Colors.grey.shade500 : const Color(0xFF94A3B8)))),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white.withAlpha(50)
                                    : (isAvailable
                                        ? AppColors.success.withAlpha(25)
                                        : (isBooked
                                            ? Colors.black.withAlpha(50)
                                            : (isDark ? Colors.white.withAlpha(15) : const Color(0xFFE2E8F0)))),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: subTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildDurationChip({
    required String label,
    required int durationVal,
    required bool isSelected,
  }) {
    const Color selectedBlue = Color(0xFF2563EB);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: selectedBlue,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        fontSize: 12,
      ),
      avatar: isSelected
          ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? selectedBlue : AppColors.border,
        ),
      ),
      onSelected: (_) => _onDurationChipSelected(durationVal),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption.copyWith(fontSize: 10)),
      ],
    );
  }
}
