import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/navigation_utils.dart';
import '../../../../core/widgets/app_date_picker_field.dart';
import '../../../academies/presentation/providers/academy_system_providers.dart';

class BookCoachPage extends ConsumerStatefulWidget {
  final String coachId;

  const BookCoachPage({super.key, required this.coachId});

  @override
  ConsumerState<BookCoachPage> createState() => _BookCoachPageState();
}

class _BookCoachPageState extends ConsumerState<BookCoachPage> {
  String _selectedSport = 'badminton';
  String _selectedDate = '2026-08-28';
  DateTime _dateObj = DateTime.now().add(const Duration(days: 1));
  String _selectedSlot = '08:00 AM';
  bool _isLoading = false;

  Future<void> _handleBookCoach() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(coachSessionRepoProvider);
      final res = await repo.bookCoachSession(
        coachId: widget.coachId,
        playerId: 'usr_101',
        sportId: _selectedSport,
        date: _selectedDate,
        startTime: _selectedSlot,
        endTime: '09:00 AM',
        price: 800.0,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Coach session booked successfully!')),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed: ${res.failureOrNull?.message}'),
              backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/coaches'),
        title: const Text('Book Coach Session'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Sport',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            DropdownButton<String>(
              value: _selectedSport,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'badminton', child: Text('Badminton')),
                DropdownMenuItem(value: 'cricket', child: Text('Cricket')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedSport = val);
              },
            ),
            const SizedBox(height: 16),
            AppDatePickerField(
              label: 'Select Coaching Date',
              selectedDate: _dateObj,
              onDateChanged: (d) {
                setState(() {
                  _dateObj = d;
                  _selectedDate = d.toString().split(" ")[0];
                });
              },
            ),
            const SizedBox(height: 16),
            const Text('Select Time Slot',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            DropdownButton<String>(
              value: _selectedSlot,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                    value: '08:00 AM',
                    child: Text('08:00 AM - 09:00 AM (₹800)')),
                DropdownMenuItem(
                    value: '09:00 AM',
                    child: Text('09:00 AM - 10:00 AM (₹800)')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedSlot = val);
              },
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleBookCoach,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Confirm Coach Booking (₹800)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
