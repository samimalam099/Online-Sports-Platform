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

    // Academy Seed Data (Academy: acad_1)
    _batches.addAll([
      Batch(
        id: 'batch_1',
        academyId: 'acad_1',
        sportId: 'cricket',
        name: 'Morning Elite Cricket Batch',
        capacity: 15,
        currentEnrollment: 12,
        schedule: 'Mon, Wed, Fri 06:30 - 08:30 AM',
        priceInRupees: 3500.0,
      ),
      Batch(
        id: 'batch_2',
        academyId: 'acad_1',
        sportId: 'badminton',
        name: 'Junior Badminton Squad',
        capacity: 10,
        currentEnrollment: 10, // FULL
        schedule: 'Tue, Thu, Sat 04:00 - 06:00 PM',
        priceInRupees: 2800.0,
        status: BatchStatus.full,
      ),
    ]);

    _memberships.addAll([
      AcademyMembership(
        id: 'mem_1',
        academyId: 'acad_1',
        playerId: 'usr_player_1',
        playerName: 'Rohan Sharma',
        batchId: 'batch_1',
        status: MembershipStatus.active,
        joinedAt: now.subtract(const Duration(days: 60)),
      ),
      AcademyMembership(
        id: 'mem_3',
        academyId: 'acad_1',
        playerId: 'usr_player_3',
        playerName: 'Kabir Sen',
        batchId: 'batch_1',
        status: MembershipStatus.active,
        joinedAt: now.subtract(const Duration(days: 45)),
      ),
      AcademyMembership(
        id: 'mem_4',
        academyId: 'acad_1',
        playerId: 'usr_player_4',
        playerName: 'Aarav Patel',
        batchId: 'batch_1',
        status: MembershipStatus.active,
        joinedAt: now.subtract(const Duration(days: 20)),
      ),
      AcademyMembership(
        id: 'mem_2',
        academyId: 'acad_1',
        playerId: 'usr_player_2',
        playerName: 'Ananya Verma',
        batchId: 'batch_2',
        status: MembershipStatus.active,
        joinedAt: now.subtract(const Duration(days: 30)),
      ),
      AcademyMembership(
        id: 'mem_5',
        academyId: 'acad_1',
        playerId: 'usr_player_5',
        playerName: 'Meera Iyer',
        batchId: 'batch_2',
        status: MembershipStatus.active,
        joinedAt: now.subtract(const Duration(days: 15)),
      ),
    ]);

    _attendanceRecords.addAll([
      AttendanceRecord(
        id: 'att_1',
        academyId: 'acad_1',
        batchId: 'batch_1',
        playerId: 'usr_player_1',
        sessionId: 'sess_cricket_101',
        status: AttendanceStatus.present,
        markedAt: now.subtract(const Duration(hours: 4)),
        markedBy: 'usr_academy_mgr_1',
      ),
    ]);

    // Coach Seed Data (Coach: coach_1)
    _coachAvailabilities.addAll([
      CoachAvailability(
        id: 'avail_1',
        coachId: 'coach_1',
        dayOfWeek: 1, // Mon
        startTime: '07:00',
        endTime: '19:00',
      ),
      CoachAvailability(
        id: 'avail_2',
        coachId: 'coach_1',
        dayOfWeek: 3, // Wed
        startTime: '07:00',
        endTime: '19:00',
      ),
    ]);

    _coachSessionNotes.addAll([
      CoachSessionNote(
        id: 'note_1',
        coachId: 'coach_1',
        playerId: 'usr_player_1',
        bookingId: 'bk_coach_1',
        notes: 'Worked on topspin forehand grip and court footwork.',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ]);

    // Organizer Seed Data (Tournament: tourn_1)
    _tournamentTeams.addAll([
      TournamentTeam(
        id: 'team_1',
        tournamentId: 'tourn_1',
        name: 'Bengaluru Super Strikers',
        captainId: 'usr_cap_1',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      TournamentTeam(
        id: 'team_2',
        tournamentId: 'tourn_1',
        name: 'Indiranagar Warriors',
        captainId: 'usr_cap_2',
        createdAt: now.subtract(const Duration(days: 9)),
      ),
    ]);

    _tournamentRegistrations.addAll([
      TournamentRegistration(
        id: 'reg_1',
        tournamentId: 'tourn_1',
        teamId: 'team_1',
        registrantName: 'Bengaluru Super Strikers',
        status: TournamentRegistrationStatus.approved,
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    ]);

    _tournamentFixtures.addAll([
      TournamentFixture(
        id: 'fix_1',
        tournamentId: 'tourn_1',
        round: 1,
        matchId: 'match_101',
        teamA: 'Bengaluru Super Strikers',
        teamB: 'Indiranagar Warriors',
        scheduledAt: now.add(const Duration(days: 2)),
      ),
    ]);
  }

  // --- ACADEMY METHODS ---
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
