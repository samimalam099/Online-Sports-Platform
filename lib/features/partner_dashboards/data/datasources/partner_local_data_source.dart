import '../../academy/domain/entities/academy_membership.dart';
import '../../academy/domain/entities/attendance_record.dart';
import '../../academy/domain/entities/batch.dart';
import '../../coach/domain/entities/coach_availability.dart';
import '../../coach/domain/entities/coach_earnings_summary.dart';
import '../../coach/domain/entities/coach_session_note.dart';
import '../../organizer/domain/entities/tournament_fixture.dart';
import '../../organizer/domain/entities/tournament_registration.dart';
import '../../organizer/domain/entities/tournament_team.dart';

class PartnerLocalDataSource {
  final List<AcademyMembership> _memberships = [];
  final List<Batch> _batches = [];
  final List<AttendanceRecord> _attendanceRecords = [];
  final List<CoachAvailability> _coachAvailabilities = [];
  final List<CoachSessionNote> _coachSessionNotes = [];
  final List<TournamentTeam> _tournamentTeams = [];
  final List<TournamentRegistration> _tournamentRegistrations = [];
  final List<TournamentFixture> _tournamentFixtures = [];

  PartnerLocalDataSource() {
    _seedData();
  }

  void _seedData() {
    final now = DateTime.now();
    _batches.add(
      const Batch(
        id: 'batch_1',
        academyId: 'acad_1',
        sportId: 'cricket',
        name: 'Morning Cricket Batch',
        capacity: 20,
        currentEnrollment: 2,
        schedule: 'Mon, Wed, Fri 07:00-08:30 AM',
        priceInRupees: 2500,
        status: BatchStatus.active,
      ),
    );

    _memberships.addAll([
      AcademyMembership(
        id: 'mem_rohan',
        academyId: 'acad_1',
        playerId: 'player_rohan',
        playerName: 'Rohan Sharma',
        batchId: 'batch_1',
        status: MembershipStatus.active,
        joinedAt: now.subtract(const Duration(days: 30)),
      ),
      AcademyMembership(
        id: 'mem_kabir',
        academyId: 'acad_1',
        playerId: 'player_kabir',
        playerName: 'Kabir Sen',
        batchId: 'batch_1',
        status: MembershipStatus.active,
        joinedAt: now.subtract(const Duration(days: 20)),
      ),
    ]);
  }

  Future<List<AcademyMembership>> getAcademyMemberships(
      String academyId) async {
    return _memberships.where((m) => m.academyId == academyId).toList();
  }

  Future<AcademyMembership> addAcademyMembership(
      AcademyMembership membership) async {
    _memberships.add(membership);
    return membership;
  }

  Future<AcademyMembership> approveMembership(String membershipId) async {
    final idx = _memberships.indexWhere((m) => m.id == membershipId);
    if (idx < 0) throw Exception('Membership not found');
    final updated = _memberships[idx].copyWith(status: MembershipStatus.active);
    _memberships[idx] = updated;
    return updated;
  }

  Future<List<Batch>> getAcademyBatches(String academyId) async {
    return _batches.where((b) => b.academyId == academyId).toList();
  }

  Future<Batch> createBatch(Batch batch) async {
    _batches.add(batch);
    return batch;
  }

  Future<List<AttendanceRecord>> getAttendance({
    required String academyId,
    required String batchId,
  }) async {
    return _attendanceRecords
        .where((a) => a.academyId == academyId && a.batchId == batchId)
        .toList();
  }

  Future<AttendanceRecord> markAttendance(AttendanceRecord record) async {
    final idx = _attendanceRecords.indexWhere((a) =>
        a.academyId == record.academyId &&
        a.batchId == record.batchId &&
        a.playerId == record.playerId &&
        a.sessionId == record.sessionId);
    if (idx >= 0) {
      _attendanceRecords[idx] = record;
    } else {
      _attendanceRecords.add(record);
    }
    return record;
  }

  Future<void> markBulkAttendance(List<AttendanceRecord> records) async {
    for (final r in records) {
      await markAttendance(r);
    }
  }

  // --- COACH METHODS ---
  Future<List<CoachAvailability>> getCoachAvailability(String coachId) async {
    return _coachAvailabilities.where((a) => a.coachId == coachId).toList();
  }

  Future<List<CoachSessionNote>> getCoachSessionNotes(String coachId) async {
    return _coachSessionNotes.where((n) => n.coachId == coachId).toList();
  }

  Future<CoachSessionNote> createSessionNote(CoachSessionNote note) async {
    _coachSessionNotes.add(note);
    return note;
  }

  Future<CoachEarningsSummary> getCoachEarnings(String coachId) async {
    return const CoachEarningsSummary(
      grossAmount: 45000.0,
      platformFee: 4500.0,
      netAmount: 40500.0,
      period: 'August 2026',
    );
  }

  // --- ORGANIZER METHODS ---
  Future<List<TournamentTeam>> getTournamentTeams(String tournamentId) async {
    return _tournamentTeams
        .where((t) => t.tournamentId == tournamentId)
        .toList();
  }

  Future<List<TournamentRegistration>> getTournamentRegistrations(
      String tournamentId) async {
    return _tournamentRegistrations
        .where((r) => r.tournamentId == tournamentId)
        .toList();
  }

  Future<List<TournamentFixture>> getTournamentFixtures(
      String tournamentId) async {
    return _tournamentFixtures
        .where((f) => f.tournamentId == tournamentId)
        .toList();
  }
}
