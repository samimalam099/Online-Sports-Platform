import '../../../grounds/domain/entities/ground_enums.dart';
import '../../../grounds/domain/entities/time_slot.dart';
import '../../domain/entities/coach.dart';
import '../../domain/entities/coach_academy_association.dart';
import '../../domain/entities/coach_booking.dart';
import '../../domain/entities/coach_enums.dart';
import '../../domain/entities/coach_experience.dart';
import '../../domain/entities/coach_pricing_plan.dart';
import '../../domain/entities/coach_qualification.dart';
import '../../domain/entities/coach_report.dart';
import '../../domain/entities/coach_review.dart';
import '../../domain/entities/coach_slot_reservation.dart';
import '../../domain/entities/coach_verification.dart';

class CoachLocalDataSource {
  final List<Coach> _coaches = [];
  final Map<String, List<TimeSlot>> _availability =
      {}; // key: "${coachId}_${date}"
  final List<CoachSlotReservation> _reservations = [];
  final List<CoachBooking> _bookings = [];
  final Map<String, List<CoachReview>> _reviews = {};
  final List<CoachReport> _reports = [];

  CoachLocalDataSource() {
    _initDemoData();
  }

  void _initDemoData() {
    // Empty clean production state
  }

  // API implementations
  List<Coach> getCoaches() => List.unmodifiable(_coaches);

  Coach? getCoachById(String id) {
    try {
      return _coaches.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<CoachReview> getCoachReviews(String coachId) {
    return _reviews[coachId] ?? [];
  }

  List<TimeSlot> getCoachAvailability(
      String coachId, String date, CoachingType type) {
    final key = '${coachId}_$date';
    if (_availability.containsKey(key)) {
      return _availability[key]!;
    }

    // Generate standard hourly slots for demo date
    final generatedSlots = [
      const TimeSlot(
        id: 'c_slot_1',
        resourceId: 'coach_res',
        startTime: '06:00 AM',
        endTime: '07:00 AM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_2',
        resourceId: 'coach_res',
        startTime: '07:00 AM',
        endTime: '08:00 AM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_3',
        resourceId: 'coach_res',
        startTime: '08:00 AM',
        endTime: '09:00 AM',
        status: SlotStatus.booked,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_4',
        resourceId: 'coach_res',
        startTime: '05:00 PM',
        endTime: '06:00 PM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_5',
        resourceId: 'coach_res',
        startTime: '06:00 PM',
        endTime: '07:00 PM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
      const TimeSlot(
        id: 'c_slot_6',
        resourceId: 'coach_res',
        startTime: '07:00 PM',
        endTime: '08:00 PM',
        status: SlotStatus.available,
        priceInPaise: 80000,
      ),
    ];

    _availability[key] = generatedSlots;
    return generatedSlots;
  }

  CoachSlotReservation reserveCoachSlot({
    required String coachId,
    required String userId,
    required String date,
    required String startTime,
    required String endTime,
  }) {
    final reservation = CoachSlotReservation(
      id: 'c_res_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      coachId: coachId,
      date: date,
      startTime: startTime,
      endTime: endTime,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      status: ReservationStatus.reserved,
    );

    _reservations.add(reservation);
    return reservation;
  }

  CoachBooking createCoachBooking(CoachBooking booking) {
    _bookings.add(booking);

    // Update slot status to booked
    final key = '${booking.coachId}_${booking.date}';
    if (_availability.containsKey(key)) {
      _availability[key] = _availability[key]!.map((s) {
        if (s.startTime == booking.startTime) {
          return s.copyWith(status: SlotStatus.booked);
        }
        return s;
      }).toList();
    }

    return booking;
  }

  List<CoachBooking> getMyCoachBookings(String userId) {
    return _bookings
        .where((b) => b.userId == userId || userId == 'current_user')
        .toList();
  }

  CoachBooking? getCoachBookingById(String bookingId) {
    try {
      return _bookings.firstWhere((b) => b.id == bookingId);
    } catch (_) {
      return null;
    }
  }

  bool cancelCoachBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] =
          _bookings[index].copyWith(status: CoachBookingStatus.cancelled);
      return true;
    }
    return false;
  }

  bool reportCoach(CoachReport report) {
    _reports.add(report);
    return true;
  }
}
