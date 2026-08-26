import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/partner_dashboards/coach/domain/entities/coach_session_note.dart';
import 'package:sports_platform/features/partner_dashboards/data/datasources/partner_local_data_source.dart';

void main() {
  group('Coach Availability & Session Notes Tests', () {
    late PartnerLocalDataSource dataSource;

    setUp(() {
      dataSource = PartnerLocalDataSource();
    });

    test('getCoachAvailability returns recurring working hours', () async {
      final avail = await dataSource.getCoachAvailability('coach_1');
      expect(avail.isNotEmpty, isTrue);
      expect(avail.first.startTime, equals('07:00'));
    });

    test('createSessionNote appends private session note', () async {
      final note = CoachSessionNote(
        id: 'note_test_1',
        coachId: 'coach_1',
        playerId: 'usr_player_1',
        bookingId: 'bk_101',
        notes: 'Great improvement on backhand serve.',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await dataSource.createSessionNote(note);
      final notes = await dataSource.getCoachSessionNotes('coach_1');
      expect(notes.any((n) => n.id == 'note_test_1'), isTrue);
    });
  });
}
