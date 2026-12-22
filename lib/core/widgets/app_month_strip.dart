import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../localization/app_localizations.dart';

class AppMonthStrip extends StatefulWidget {
  final Set<String> selectedMonths; // e.g. {'2026-09', '2026-10'}
  final ValueChanged<Set<String>> onMonthsChanged;
  final int monthsCount;

  const AppMonthStrip({
    super.key,
    required this.selectedMonths,
    required this.onMonthsChanged,
    this.monthsCount = 12,
  });

  @override
  State<AppMonthStrip> createState() => _AppMonthStripState();
}

class _AppMonthStripState extends State<AppMonthStrip> {
  late List<DateTime> _months;

  @override
  void initState() {
    super.initState();
    _generateMonths();
  }

  void _generateMonths() {
    final now = DateTime.now();
    _months = List.generate(widget.monthsCount, (i) {
      return DateTime(now.year, now.month + i, 1);
    });
  }

  String _formatMonthKey(DateTime dt) {
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    return '$y-$m';
  }

  String _getMonthAbbr(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC'
    ];
    return months[(month - 1) % 12];
  }

  void _applyQuickFilter(int count) {
    final newSet = <String>{};
    for (int i = 0; i < count && i < _months.length; i++) {
      newSet.add(_formatMonthKey(_months[i]));
    }
    widget.onMonthsChanged(newSet);
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const Color selectedBlue = Color(0xFF2563EB);
    const Color bookedRed = Color(0xFFEF4444);

    final firstMonth = _months.first;
    final lastMonth = _months.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month Range Header & Legend Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                children: [
                  const Icon(Icons.calendar_view_month_rounded,
                      color: selectedBlue, size: 20),
                  AppSpacing.gapXs,
                  Expanded(
                    child: Text(
                      '${_getMonthAbbr(firstMonth.month)} ${firstMonth.year} - ${_getMonthAbbr(lastMonth.month)} ${lastMonth.year}',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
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
                _buildLegendDot(Colors.grey.shade400, context.tr('Available')),
                _buildLegendDot(selectedBlue, context.tr('Selected')),
                _buildLegendDot(bookedRed, context.tr('Closed')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Quick Duration Chips (1 Month, 3 Months, 6 Months, 1 Year)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildQuickFilterChip(context.tr('1 Month'), 1),
              const SizedBox(width: 6),
              _buildQuickFilterChip(context.tr('3 Months'), 3),
              const SizedBox(width: 6),
              _buildQuickFilterChip(context.tr('6 Months'), 6),
              const SizedBox(width: 6),
              _buildQuickFilterChip(context.tr('1 Year'), 12),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Month Strip Scrollable Cards
        SizedBox(
          height: 76,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _months.length,
            itemBuilder: (context, index) {
              final monthDt = _months[index];
              final monthKey = _formatMonthKey(monthDt);
              final isSelected = widget.selectedMonths.contains(monthKey);
              final isFirstMonth = index == 0;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () {
                    final currentSet = Set<String>.from(widget.selectedMonths);
                    if (isSelected) {
                      if (currentSet.length > 1) {
                        currentSet.remove(monthKey);
                      }
                    } else {
                      currentSet.add(monthKey);
                    }
                    widget.onMonthsChanged(currentSet);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 64,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? selectedBlue
                          : (isDark
                              ? AppColors.darkSurfaceVariant
                              : Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? selectedBlue
                            : (isDark
                                ? Colors.white24
                                : Colors.grey.shade300),
                        width: isSelected ? 2.0 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getMonthAbbr(monthDt.month),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                    ? Colors.white70
                                    : AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          monthDt.year.toString(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                    ? Colors.white
                                    : AppColors.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withAlpha(50)
                                : (isFirstMonth
                                    ? selectedBlue.withAlpha(20)
                                    : Colors.transparent),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isFirstMonth ? context.tr('START') : '•',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : (isFirstMonth
                                      ? selectedBlue
                                      : Colors.grey),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickFilterChip(String label, int monthsCount) {
    final isSelected = widget.selectedMonths.length == monthsCount;

    return InkWell(
      onTap: () => _applyQuickFilter(monthsCount),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF2563EB)
              : const Color(0xFF2563EB).withAlpha(20),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF2563EB),
          ),
        ),
      ),
    );
  }
}
