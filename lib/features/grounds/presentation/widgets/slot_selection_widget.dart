import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../../../core/widgets/app_calendar_strip.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/time_slot.dart';

class SlotSelectionWidget extends StatelessWidget {
  final List<TimeSlot> slots;
  final List<TimeSlot> selectedSlots;
  final ValueChanged<TimeSlot> onSlotToggled;
  final String selectedDate;
  final List<String> selectedDates;
  final ValueChanged<String> onDateSelected;
  final ValueChanged<List<String>> onDatesSelected;

  const SlotSelectionWidget({
    super.key,
    required this.slots,
    required this.selectedSlots,
    required this.onSlotToggled,
    required this.selectedDate,
    required this.selectedDates,
    required this.onDateSelected,
    required this.onDatesSelected,
  });

  String _formatDateLabel(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime _parseSelectedDate() {
    try {
      final parts = selectedDate.split('-');
      if (parts.length == 3) {
        return DateTime(
            int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      }
    } catch (_) {}
    return DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Color definitions requested by user:
    // Selected = Blue (Color(0xFF2563EB))
    // Booked = Red (Color(0xFFEF4444))
    // Available = White (Colors.white)
    const Color selectedBlue = Color(0xFF2563EB);
    const Color bookedRed = Color(0xFFEF4444);
    final Color availableWhite =
        isDark ? AppColors.darkSurfaceVariant : Colors.white;

    final currentDt = _parseSelectedDate();
    final currentDtList = selectedDates.isNotEmpty
        ? selectedDates.map((dStr) {
            try {
              final p = dStr.split('-');
              return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
            } catch (_) {
              return currentDt;
            }
          }).toList()
        : [currentDt];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. 30-Day Multi-Date Calendar Strip Component
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Select Date (1 Month Extended Booking)',
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            if (selectedDates.length > 1) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: selectedBlue.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: selectedBlue.withAlpha(100)),
                ),
                child: Text(
                  '${selectedDates.length} Dates Selected',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: selectedBlue,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        AppCalendarStrip(
          selectedDate: currentDt,
          selectedDates: currentDtList,
          daysCount: 30, // 1 full month booking extension
          onDateSelected: (newDt) {
            onDateSelected(_formatDateLabel(newDt));
          },
          onDatesSelected: (newDtList) {
            onDatesSelected(newDtList.map((dt) => _formatDateLabel(dt)).toList());
          },
        ),
        const SizedBox(height: AppSpacing.md),

        // 2. Time Slot Section Header & Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Available Slots',
                      style:
                          AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
                  if (selectedSlots.isNotEmpty)
                    Text(
                      '${selectedSlots.length} slot(s) x ${selectedDates.length} date(s) = ${selectedSlots.length * selectedDates.length} total slot(s)',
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
            Row(
              children: [
                _buildLegendItem(selectedBlue, 'Selected'),
                const SizedBox(width: 8),
                _buildLegendItem(Colors.grey.shade400, 'Available'),
                const SizedBox(width: 8),
                _buildLegendItem(bookedRed, 'Booked'),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // 3. Time Slot Grid (Multi-Slot Selection)
        if (slots.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24.0),
            child: Center(
              child: Text('No slots available for selected date.'),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: slots.length,
            itemBuilder: (context, index) {
              final slot = slots[index];
              final isSelected = selectedSlots.any((s) => s.id == slot.id);
              final isAvailable = slot.status == SlotStatus.available;
              final priceText =
                  GroundBookingPriceCalculator.formatPaiseToRupees(
                      slot.priceInPaise);

              Color bgColor;
              Color borderColor;
              Color textColor;
              Color subTextColor;

              if (isSelected) {
                // Selected Slot = Blue
                bgColor = selectedBlue;
                borderColor = selectedBlue;
                textColor = Colors.white;
                subTextColor = Colors.white.withAlpha(220);
              } else if (isAvailable) {
                // Available Slot = White
                bgColor = availableWhite;
                borderColor = AppColors.success;
                textColor = isDark ? Colors.white : AppColors.textPrimary;
                subTextColor = AppColors.textSecondary;
              } else {
                // Booked Slot = Red
                bgColor = bookedRed;
                borderColor = bookedRed;
                textColor = Colors.white;
                subTextColor = Colors.white.withAlpha(220);
              }

              return InkWell(
                onTap: isAvailable ? () => onSlotToggled(slot) : null,
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: borderColor, width: isSelected ? 2.5 : 1.2),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: selectedBlue.withAlpha(100),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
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
                              padding: EdgeInsets.only(right: 2.0),
                              child: Icon(Icons.check_circle_rounded,
                                  size: 12, color: Colors.white),
                            ),
                          Text(
                            slot.startTime,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              decoration: !isAvailable && !isSelected
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        isAvailable
                            ? priceText
                            : (isSelected ? priceText : 'BOOKED'),
                        style: AppTypography.caption.copyWith(
                          color: subTextColor,
                          fontSize: 10,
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
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption.copyWith(fontSize: 10)),
      ],
    );
  }
}
