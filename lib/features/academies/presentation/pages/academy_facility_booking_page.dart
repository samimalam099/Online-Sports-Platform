import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_date_picker_field.dart';
import '../providers/academy_system_providers.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';

import '../../../../core/localization/app_localizations.dart';
class AcademyFacilityBookingPage extends ConsumerStatefulWidget {
  final String facilityId;

  const AcademyFacilityBookingPage({super.key, required this.facilityId});

  @override
  ConsumerState<AcademyFacilityBookingPage> createState() =>
      _AcademyFacilityBookingPageState();
}

class _AcademyFacilityBookingPageState
    extends ConsumerState<AcademyFacilityBookingPage> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedSlot = '06:00 PM - 07:00 PM';
  bool _isLoading = false;

  Future<void> _handleFacilityBooking() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(academyFacilityRepoProvider);
      final accessRes = await repo.validateFacilityAccess(
        facilityId: widget.facilityId,
        userId: ref.read(currentUserProvider)?.id ?? '',
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (accessRes.isSuccess && (accessRes.dataOrNull ?? false)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Facility booked for ${_selectedDate.toString().split(" ")[0]} $_selectedSlot!')),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                context.tr('Access Denied: This facility requires an active Academy Membership.')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Error: {toString}', {'toString': '${e.toString()}'}))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Book Academy Facility'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppDatePickerField(
              label: context.tr('Select Booking Date'),
              selectedDate: _selectedDate,
              onDateChanged: (d) => setState(() => _selectedDate = d),
            ),
            const SizedBox(height: 16),
            Text(context.tr('Select Time Slot'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            DropdownButton<String>(
              value: _selectedSlot,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                    value: '06:00 AM - 07:00 AM',
                    child: Text(context.tr('06:00 AM - 07:00 AM (Available)'))),
                DropdownMenuItem(
                    value: '06:00 PM - 07:00 PM',
                    child: Text(context.tr('06:00 PM - 07:00 PM (Available)'))),
                DropdownMenuItem(
                    value: '07:00 PM - 08:00 PM',
                    child: Text(context.tr('07:00 PM - 08:00 PM (Available)'))),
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
                onPressed: _isLoading ? null : _handleFacilityBooking,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(context.tr('Confirm Facility Booking')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
