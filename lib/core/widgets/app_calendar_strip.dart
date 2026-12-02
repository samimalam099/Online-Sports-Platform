import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../localization/app_localizations.dart';

class AppCalendarStrip extends StatefulWidget {
  final DateTime selectedDate;
  final List<DateTime>? selectedDates;
  final ValueChanged<DateTime>? onDateSelected;
  final ValueChanged<List<DateTime>>? onDatesSelected;
  final int daysCount;
  final Map<DateTime, bool>?
      availabilityMap; // true = available, false = booked

  const AppCalendarStrip({
    super.key,
    required this.selectedDate,
    this.selectedDates,
    this.onDateSelected,
    this.onDatesSelected,
    this.daysCount = 30, // Extended to 1 full month (30 days)
    this.availabilityMap,
  });

  @override
  State<AppCalendarStrip> createState() => _AppCalendarStripState();
}

class _AppCalendarStripState extends State<AppCalendarStrip> {
  late List<DateTime> _dates;

  @override
  void initState() {
    super.initState();
    _generateDates();
  }

  @override
  void didUpdateWidget(covariant AppCalendarStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.daysCount != widget.daysCount) {
      _generateDates();
    }
  }

  void _generateDates() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _dates = List.generate(
      widget.daysCount,
      (i) => today.add(Duration(days: i)),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _getDayAbbr(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[(weekday - 1) % 7];
  }

  String _getMonthName(int month) {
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
    return months[(month - 1) % 12];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Color definitions requested by user:
    // Available = White, Selected = Blue, Booked = Red
    const Color selectedBlue = Color(0xFF2563EB); // Electric Blue
    const Color bookedRed = Color(0xFFEF4444); // Red
    final Color availableWhite = isDark ? Colors.white12 : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month Header & Status Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_month_rounded,
                    color: selectedBlue, size: 20),
                AppSpacing.gapXs,
                Text(
                  '${context.tr(_getMonthName(widget.selectedDate.month))} ${widget.selectedDate.year}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            // Quick Status Legend (White=Available, Blue=Selected, Red=Booked)
            Row(
              children: [
                _buildLegendDot(Colors.grey.shade400, context.tr('Available')),
                AppSpacing.gapXs,
                _buildLegendDot(selectedBlue, context.tr('Selected')),
                AppSpacing.gapXs,
                _buildLegendDot(bookedRed, context.tr('Booked')),
              ],
            ),
          ],
        ),
        AppSpacing.gapSm,

        // Quick Presets Bar
        Row(
          children: [
            _buildQuickPresetChip(
              context,
              keyName: 'Today',
              label: context.tr('Today'),
              targetDate: today,
            ),
            AppSpacing.gapXs,
            _buildQuickPresetChip(
              context,
              keyName: 'Tomorrow',
              label: context.tr('Tomorrow'),
              targetDate: today.add(const Duration(days: 1)),
            ),
            AppSpacing.gapXs,
            _buildQuickPresetChip(
              context,
              keyName: 'Weekend',
              label: context.tr('Weekend'),
              targetDate: _getNextWeekend(today),
            ),
            AppSpacing.gapXs,
            _buildQuickPresetChip(
              context,
              keyName: 'Next Week',
              label: context.tr('Next Week'),
              targetDate: today.add(const Duration(days: 7)),
            ),
          ],
        ),
        AppSpacing.gapSm,

        // Horizontal Scrollable 30-Day Calendar Strip
        SizedBox(
          height: 85,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (ctx, index) {
              final date = _dates[index];
              final isSelected = (widget.selectedDates != null && widget.selectedDates!.isNotEmpty)
                  ? widget.selectedDates!.any((d) => _isSameDay(d, date))
                  : _isSameDay(date, widget.selectedDate);
              final isToday = _isSameDay(date, today);

              // Check availability: default is true unless specified as false
              final isBooked = widget.availabilityMap != null &&
                  widget.availabilityMap![
                          DateTime(date.year, date.month, date.day)] ==
                      false;

              // Card Background Color Logic:
              // 1. Selected = Blue (Color(0xFF2563EB))
              // 2. Booked = Red (Color(0xFFEF4444))
              // 3. Available = White (Colors.white)
              Color cardColor;
              Color textColor;
              Border border;

              if (isSelected) {
                cardColor = selectedBlue;
                textColor = Colors.white;
                border = Border.all(color: selectedBlue, width: 2);
              } else if (isBooked) {
                cardColor = bookedRed;
                textColor = Colors.white;
                border = Border.all(color: bookedRed, width: 1);
              } else {
                cardColor = availableWhite;
                textColor = isDark ? Colors.white : Colors.black87;
                border = Border.all(
                  color: isToday
                      ? selectedBlue
                      : (isDark ? Colors.white24 : Colors.grey.shade300),
                  width: isToday ? 2 : 1,
                );
              }

              return GestureDetector(
                onTap: isBooked
                    ? null
                    : () {
                        widget.onDateSelected?.call(date);
                        widget.onDatesSelected?.call([date]);
                      },
                onLongPress: isBooked
                    ? null
                    : () {
                        if (widget.onDatesSelected != null) {
                          final currentList = List<DateTime>.from(
                              widget.selectedDates ?? [widget.selectedDate]);
                          final existingIndex = currentList
                              .indexWhere((d) => _isSameDay(d, date));
                          if (existingIndex >= 0) {
                            if (currentList.length > 1) {
                              currentList.removeAt(existingIndex);
                            }
                          } else {
                            currentList.add(date);
                          }
                          widget.onDatesSelected!(currentList);
                        }
                        widget.onDateSelected?.call(date);
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 60,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: border,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: selectedBlue.withAlpha(100),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : (isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withAlpha(10),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                )
                              ]),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        context.tr(_getDayAbbr(date.weekday)),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected || isBooked
                              ? Colors.white.withAlpha(220)
                              : (isDark ? Colors.white70 : Colors.black54),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (isBooked)
                        Text(
                          context.tr('FULL'),
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )
                      else if (isToday && !isSelected)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: selectedBlue.withAlpha(30),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            context.tr('TODAY'),
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: selectedBlue,
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                isSelected ? Colors.white : AppColors.success,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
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
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  DateTime _getNextWeekend(DateTime today) {
    int daysUntilSat = (DateTime.saturday - today.weekday + 7) % 7;
    if (daysUntilSat == 0) return today;
    return today.add(Duration(days: daysUntilSat));
  }

  Widget _buildQuickPresetChip(
    BuildContext context, {
    required String keyName,
    required String label,
    required DateTime targetDate,
  }) {
    final isSelected = (widget.selectedDates != null && widget.selectedDates!.isNotEmpty)
        ? widget.selectedDates!.any((d) => _isSameDay(d, targetDate))
        : _isSameDay(widget.selectedDate, targetDate);
    const Color selectedBlue = Color(0xFF2563EB);

    return GestureDetector(
      onTap: () {
        if (widget.onDatesSelected != null) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          if (keyName == 'Weekend') {
            final sat = _getNextWeekend(today);
            final sun = sat.add(const Duration(days: 1));
            widget.onDatesSelected!([sat, sun]);
          } else if (keyName == 'Next Week') {
            final nextMon = today.add(Duration(days: (DateTime.monday - today.weekday + 7) % 7 + 7));
            final weekDates = List.generate(7, (i) => nextMon.add(Duration(days: i)));
            widget.onDatesSelected!(weekDates);
          } else {
            widget.onDatesSelected!([targetDate]);
          }
        }
        widget.onDateSelected?.call(targetDate);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? selectedBlue : selectedBlue.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : selectedBlue,
          ),
        ),
      ),
    );
  }
}
