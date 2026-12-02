import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_calendar_strip.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../providers/academy_providers.dart';
import '../providers/booking_providers.dart';

import '../../../../core/utils/navigation_utils.dart';

import '../../../../core/localization/app_localizations.dart';
class BookSessionPage extends ConsumerStatefulWidget {
  final String academyId;

  const BookSessionPage({super.key, required this.academyId});

  @override
  ConsumerState<BookSessionPage> createState() => _BookSessionPageState();
}

class _BookSessionPageState extends ConsumerState<BookSessionPage> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedSlot = '10:00 AM – 11:30 AM';
  bool _isBooked = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final academyAsync = ref.watch(academyDetailProvider(widget.academyId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/academies'),
        title: Text(context.tr('Book Extra Training Session')),
      ),
      body: SafeArea(
        child: academyAsync.when(
          data: (academy) {
            if (academy == null) {
              return AppErrorView(message: context.tr('Academy not found.'));
            }

            if (_isBooked) {
              return Padding(
                padding: AppSpacing.insetAllLg,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        size: 64, color: AppColors.success),
                    AppSpacing.gapMd,
                    Text(context.tr('Extra Session Booked!'),
                        style: theme.textTheme.headlineSmall),
                    AppSpacing.gapSm,
                    Text(
                      context.tr('Session confirmed at {name} for {day}/{month}/{year} at {selectedSlot}.', {'name': '${academy.name}', 'day': '${_selectedDate.day}', 'month': '${_selectedDate.month}', 'year': '${_selectedDate.year}', 'selectedSlot': '$_selectedSlot'}),
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.gapLg,
                    AppButton(
                      text: context.tr('View My Bookings'),
                      onPressed: () {
                        context.go('/bookings');
                      },
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: AppSpacing.insetAllMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    child: Row(
                      children: [
                        const Icon(Icons.school_rounded,
                            color: AppColors.primary, size: 28),
                        AppSpacing.gapMd,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(academy.name,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            Text(context.tr('Member Extra Training Session'),
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapLg,

                  AppCalendarStrip(
                    selectedDate: _selectedDate,
                    onDateSelected: (date) {
                      setState(() => _selectedDate = date);
                    },
                  ),
                  AppSpacing.gapLg,

                  // Available Time Slots
                  Text(context.tr('Available Time Slots'),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      '07:00 AM – 08:30 AM',
                      '10:00 AM – 11:30 AM',
                      '04:00 PM – 05:30 PM'
                    ].map((slot) {
                      final isSelected = _selectedSlot == slot;
                      return ChoiceChip(
                        label: Text(slot),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        onSelected: (_) {
                          setState(() => _selectedSlot = slot);
                        },
                      );
                    }).toList(),
                  ),
                  AppSpacing.gapLg,

                  // Price
                  AppCard(
                    backgroundColor: AppColors.primary.withAlpha(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('Extra Session Price'),
                            style: theme.textTheme.titleSmall),
                        Text('₹300',
                            style: theme.textTheme.titleLarge?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  AppSpacing.gapLg,

                  AppButton(
                    text: context.tr('Confirm & Book Session'),
                    onPressed: _selectedSlot != null
                        ? () {
                            setState(() => _isBooked = true);
                            ref.invalidate(myBookingsProvider);
                          }
                        : null,
                  ),
                ],
              ),
            );
          },
          loading: () =>
              AppLoading(message: context.tr('Loading session options...')),
          error: (err, _) => AppErrorView(message: err.toString()),
        ),
      ),
    );
  }
}
