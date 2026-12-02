import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../localization/app_localizations.dart';

class AppDatePickerField extends StatelessWidget {
  final String label;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const AppDatePickerField({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.onDateChanged,
    this.firstDate,
    this.lastDate,
  });

  String _formatDate(BuildContext context, DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final dayStr = context.tr(days[(date.weekday - 1) % 7]);
    final monthStr = context.tr(months[(date.month - 1) % 12]);
    return '$dayStr, ${date.day} $monthStr ${date.year}';
  }

  void _showRichDatePickerModal(BuildContext context) {
    final now = DateTime.now();
    final start = firstDate ?? DateTime(now.year, now.month, now.day);
    // Extended booking date range: 30 days (1 full month)
    final end = lastDate ?? start.add(const Duration(days: 30));

    const Color selectedBlue = Color(0xFF2563EB);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: AppSpacing.insetAllLg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.tr(label),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                AppSpacing.gapSm,

                // Quick Presets Bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildPresetPill(
                        ctx,
                        label: ctx.tr('Today'),
                        target: start,
                      ),
                      AppSpacing.gapSm,
                      _buildPresetPill(
                        ctx,
                        label: ctx.tr('Tomorrow'),
                        target: start.add(const Duration(days: 1)),
                      ),
                      AppSpacing.gapSm,
                      _buildPresetPill(
                        ctx,
                        label: ctx.tr('This Saturday'),
                        target: _getSaturday(start),
                      ),
                      AppSpacing.gapSm,
                      _buildPresetPill(
                        ctx,
                        label: ctx.tr('Next Week'),
                        target: start.add(const Duration(days: 7)),
                      ),
                    ],
                  ),
                ),
                AppSpacing.gapMd,
                const Divider(),

                // Calendar View Widget styled with Blue accent
                Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: Theme.of(context).colorScheme.copyWith(
                          primary: selectedBlue, // Selected date color = Blue
                        ),
                  ),
                  child: SizedBox(
                    height: 320,
                    child: CalendarDatePicker(
                      initialDate:
                          selectedDate.isBefore(start) ? start : selectedDate,
                      firstDate: start,
                      lastDate: end,
                      onDateChanged: (picked) {
                        onDateChanged(picked);
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  DateTime _getSaturday(DateTime from) {
    int daysUntilSat = (DateTime.saturday - from.weekday + 7) % 7;
    if (daysUntilSat == 0) return from;
    return from.add(Duration(days: daysUntilSat));
  }

  Widget _buildPresetPill(BuildContext context,
      {required String label, required DateTime target}) {
    final isSelected = selectedDate.year == target.year &&
        selectedDate.month == target.month &&
        selectedDate.day == target.day;

    const Color selectedBlue = Color(0xFF2563EB);

    return ActionChip(
      label: Text(label),
      backgroundColor: isSelected ? selectedBlue : selectedBlue.withAlpha(20),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : selectedBlue,
        fontWeight: FontWeight.bold,
      ),
      onPressed: () {
        onDateChanged(target);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const Color selectedBlue = Color(0xFF2563EB);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(label),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        AppSpacing.gapXs,
        InkWell(
          onTap: () => _showRichDatePickerModal(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: AppSpacing.insetAllMd,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : Colors.white, // Available container = White in light theme
              border: Border.all(
                color: selectedBlue.withAlpha(120),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: selectedBlue.withAlpha(20),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selectedBlue.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: selectedBlue,
                        size: 20,
                      ),
                    ),
                    AppSpacing.gapMd,
                    Text(
                      _formatDate(context, selectedDate),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Icon(
                  Icons.arrow_drop_down_circle_outlined,
                  color: selectedBlue,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
