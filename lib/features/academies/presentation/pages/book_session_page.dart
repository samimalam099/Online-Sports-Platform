import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../providers/academy_providers.dart';
import '../providers/booking_providers.dart';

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
        title: const Text('Book Extra Training Session'),
      ),
      body: SafeArea(
        child: academyAsync.when(
          data: (academy) {
            if (academy == null) {
              return const AppErrorView(message: 'Academy not found.');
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
                    Text('Extra Session Booked!',
                        style: theme.textTheme.headlineSmall),
                    AppSpacing.gapSm,
                    Text(
                      'Session confirmed at ${academy.name} for ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year} at $_selectedSlot.',
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.gapLg,
                    AppButton(
                      text: 'View My Bookings',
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
                            Text('Member Extra Training Session',
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapLg,

                  // Select Date
                  Text('Select Training Date',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  AppSpacing.gapSm,
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: AppSpacing.insetAllMd,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.darkBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              'Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          const Icon(Icons.calendar_month_rounded,
                              color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapLg,

                  // Available Time Slots
                  Text('Available Time Slots',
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
                        Text('Extra Session Price',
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
                    text: 'Confirm & Book Session',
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
              const AppLoading(message: 'Loading session options...'),
          error: (err, _) => AppErrorView(message: err.toString()),
        ),
      ),
    );
  }
}
