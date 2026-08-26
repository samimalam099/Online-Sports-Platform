import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/ground_booking_price_calculator.dart';
import '../../domain/entities/ground_enums.dart';
import '../../domain/entities/time_slot.dart';

class SlotSelectionWidget extends StatelessWidget {
  final List<TimeSlot> slots;
  final TimeSlot? selectedSlot;
  final ValueChanged<TimeSlot> onSlotSelected;
  final String selectedDate;
  final ValueChanged<String> onDateSelected;

  const SlotSelectionWidget({
    super.key,
    required this.slots,
    required this.selectedSlot,
    required this.onSlotSelected,
    required this.selectedDate,
    required this.onDateSelected,
  });

  String _formatDateLabel(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayStr = _formatDateLabel(now);
    final tomorrowStr = _formatDateLabel(now.add(const Duration(days: 1)));
    final dayAfterStr = _formatDateLabel(now.add(const Duration(days: 2)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date Selector Bar
        Text('Select Date',
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildDateChip('Today', todayStr),
              const SizedBox(width: 8),
              _buildDateChip('Tomorrow', tomorrowStr),
              const SizedBox(width: 8),
              _buildDateChip('Day After', dayAfterStr),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Time Slot Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Available Slots',
                style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
            Row(
              children: [
                _buildLegendItem(AppColors.primary, 'Selected'),
                const SizedBox(width: 8),
                _buildLegendItem(AppColors.success, 'Available'),
                const SizedBox(width: 8),
                _buildLegendItem(Colors.grey, 'Booked'),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // Slot Grid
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
              final isSelected = selectedSlot?.id == slot.id;
              final isAvailable = slot.status == SlotStatus.available;
              final priceText =
                  GroundBookingPriceCalculator.formatPaiseToRupees(
                      slot.priceInPaise);

              Color bgColor;
              Color borderColor;
              Color textColor;

              if (isSelected) {
                bgColor = AppColors.primary;
                borderColor = AppColors.primary;
                textColor = Colors.white;
              } else if (isAvailable) {
                bgColor = AppColors.surface;
                borderColor = AppColors.success;
                textColor = AppColors.textPrimary;
              } else {
                bgColor = Colors.grey.shade200;
                borderColor = Colors.grey.shade300;
                textColor = Colors.grey.shade500;
              }

              return InkWell(
                onTap: isAvailable ? () => onSlotSelected(slot) : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: borderColor, width: isSelected ? 2 : 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        slot.startTime,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      Text(
                        priceText,
                        style: AppTypography.caption.copyWith(
                          color: isSelected
                              ? Colors.white70
                              : AppColors.textSecondary,
                          fontSize: 10,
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

  Widget _buildDateChip(String label, String dateStr) {
    final isSelected = selectedDate == dateStr;
    return ChoiceChip(
      label: Column(
        children: [
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          Text(dateStr, style: const TextStyle(fontSize: 10)),
        ],
      ),
      selected: isSelected,
      onSelected: (val) {
        if (val) onDateSelected(dateStr);
      },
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
