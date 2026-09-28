import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../../../../core/widgets/app_date_picker_field.dart';
import '../../../sports/presentation/providers/sports_providers.dart';
import '../../domain/entities/coach_enums.dart';
import '../providers/coach_providers.dart';

class BookCoachPage extends ConsumerStatefulWidget {
  final String coachId;

  const BookCoachPage({super.key, required this.coachId});

  @override
  ConsumerState<BookCoachPage> createState() => _BookCoachPageState();
}

class _BookCoachPageState extends ConsumerState<BookCoachPage> {
  String? _selectedSportId;
  late DateTime _dateObj;
  late String _selectedDate;
  String? _selectedSlot;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _dateObj = DateTime.now().add(const Duration(days: 1));
    _selectedDate = _dateObj.toString().split(' ')[0];
  }

  Future<void> _handleBookCoach({
    required String coachName,
    required double hourlyPrice,
    required String sportId,
    required String sportName,
    required String pricingPlanId,
  }) async {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an available time slot.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final bookingRepo = ref.read(coachBookingRepositoryProvider);

      final slotParts = _selectedSlot!.split(' - ');
      final startTime = slotParts.first;
      final endTime = slotParts.length > 1 ? slotParts.last : '09:00 AM';

      final booking = await bookingRepo.createCoachBooking(
        reservationId: 'res_${DateTime.now().millisecondsSinceEpoch}',
        userId: '', // Derived from JWT on backend
        coachId: widget.coachId,
        coachName: coachName,
        pricingPlanId: pricingPlanId,
        coachingType: CoachingType.oneToOne,
        sportId: sportId,
        sportName: sportName,
        date: _selectedDate,
        startTime: startTime,
        endTime: endTime,
        paymentId: 'pay_online',
        amountInPaise: (hourlyPrice * 100).toInt(),
        platformFeeInPaise: 0,
        taxInPaise: 0,
        totalAmountInPaise: (hourlyPrice * 100).toInt(),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      ref.invalidate(myCoachBookingsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Coach session booked successfully! Ref: ${booking.bookingNumber}')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final coachAsync = ref.watch(coachDetailsProvider(widget.coachId));
    final sportsAsync = ref.watch(allSportsProvider);
    final availabilityAsync = ref.watch(coachAvailabilityProvider((
      coachId: widget.coachId,
      date: _selectedDate,
      coachingType: CoachingType.oneToOne,
    )));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/coaches'),
        title: const Text('Book Coach Session'),
      ),
      body: coachAsync.when(
        data: (coach) {
          if (coach == null) {
            return const Center(child: Text('Coach not found'));
          }

          final price = coach.startingPriceInPaise > 0
              ? coach.startingPriceInPaise / 100
              : 800.0;
          final pricingPlanId = coach.pricingPlans.firstOrNull?.id ?? 'plan_std';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coach.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  '${coach.specializations.join(", ")} • ₹${price.toInt()}/hr',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 20),

                // Select Sport
                const Text('Select Sport',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 6),
                sportsAsync.when(
                  data: (sports) {
                    if (sports.isEmpty) {
                      return const Text('No sports available');
                    }
                    if (_selectedSportId == null && sports.isNotEmpty) {
                      _selectedSportId = sports.first.id;
                    }
                    final selectedSport = sports.firstWhere(
                      (s) => s.id == _selectedSportId,
                      orElse: () => sports.first,
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButton<String>(
                          value: _selectedSportId,
                          isExpanded: true,
                          items: sports.map((s) {
                            return DropdownMenuItem(value: s.id, child: Text(s.name));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSportId = val);
                          },
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () => _handleBookCoach(
                                      coachName: coach.name,
                                      hourlyPrice: price,
                                      sportId: selectedSport.id,
                                      sportName: selectedSport.name,
                                      pricingPlanId: pricingPlanId,
                                    ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0E395B),
                              foregroundColor: Colors.white,
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text('Confirm Coach Booking (₹${price.toInt()})'),
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const Text('Failed to load sports'),
                ),

                const SizedBox(height: 16),

                // Select Date
                AppDatePickerField(
                  label: 'Select Coaching Date',
                  selectedDate: _dateObj,
                  onDateChanged: (d) {
                    setState(() {
                      _dateObj = d;
                      _selectedDate = d.toString().split(' ')[0];
                      _selectedSlot = null;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Available Time Slots
                const Text('Available Time Slots',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 6),
                availabilityAsync.when(
                  data: (slots) {
                    if (slots.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'No available slots for selected date.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }
                    if (_selectedSlot == null && slots.any((s) => s.status.name == 'available')) {
                      final avail = slots.firstWhere((s) => s.status.name == 'available');
                      _selectedSlot = '${avail.startTime} - ${avail.endTime}';
                    }
                    return DropdownButton<String>(
                      value: _selectedSlot,
                      isExpanded: true,
                      hint: const Text('Select a slot'),
                      items: slots.where((s) => s.status.name == 'available').map((s) {
                        final label = '${s.startTime} - ${s.endTime} (₹${(s.priceInPaise ~/ 100)})';
                        return DropdownMenuItem(
                          value: '${s.startTime} - ${s.endTime}',
                          child: Text(label),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedSlot = val);
                      },
                    );
                  },
                  loading: () => const LinearProgressIndicator(),
                  error: (err, _) => Text('Unable to load slots: $err'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Unable to load coach data: $err')),
      ),
    );
  }
}
