import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/partner_local_data_source.dart';
import '../../academy/domain/entities/academy_membership.dart';
import '../../academy/domain/entities/attendance_record.dart';
import '../../academy/domain/entities/batch.dart';
import '../../coach/domain/entities/coach_availability.dart';
import '../../coach/domain/entities/coach_earnings_summary.dart';
import '../../coach/domain/entities/coach_session_note.dart';
import '../../organizer/domain/entities/tournament_fixture.dart';
import '../../organizer/domain/entities/tournament_team.dart';
import '../../organizer/domain/services/tournament_format_engine.dart';
import '../../../tournaments/data/datasources/tournament_remote_data_source.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';

// Infrastructure Providers
final partnerLocalDataSourceProvider = Provider<PartnerLocalDataSource>((ref) {
  return PartnerLocalDataSource();
});

final tournamentFormatEngineProvider = Provider<TournamentFormatEngine>((ref) {
  return TournamentFormatEngine();
});

// Active Workspace Role State
final activeWorkspaceRoleProvider = StateProvider<String>((ref) => 'player');

// Academy Providers
final academyMembershipsProvider =
    FutureProvider.family<List<AcademyMembership>, String>(
        (ref, academyId) async {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return ds.getAcademyMemberships(academyId);
});

class AcademyBatchesNotifier extends StateNotifier<AsyncValue<List<Batch>>> {
  final PartnerLocalDataSource _ds;
  final String _academyId;

  AcademyBatchesNotifier(this._ds, this._academyId)
      : super(const AsyncValue.loading()) {
    loadBatches();
  }

  Future<void> loadBatches() async {
    try {
      state = const AsyncValue.loading();
      final batches = await _ds.getAcademyBatches(_academyId);
      state = AsyncValue.data(batches);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createBatch(Batch batch) async {
    await _ds.createBatch(batch);
    await loadBatches();
  }
}

final academyBatchesProvider = StateNotifierProvider.family<
    AcademyBatchesNotifier, AsyncValue<List<Batch>>, String>((ref, academyId) {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return AcademyBatchesNotifier(ds, academyId);
});

class AcademyAttendanceNotifier
    extends StateNotifier<AsyncValue<List<AttendanceRecord>>> {
  final PartnerLocalDataSource _ds;

  AcademyAttendanceNotifier(this._ds) : super(const AsyncValue.loading());

  Future<void> loadAttendance({
    required String academyId,
    required String batchId,
  }) async {
    try {
      state = const AsyncValue.loading();
      final records = await _ds.getAttendance(
        academyId: academyId,
        batchId: batchId,
      );
      state = AsyncValue.data(records);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAttendance(AttendanceRecord record) async {
    await _ds.markAttendance(record);
    await loadAttendance(
      academyId: record.academyId,
      batchId: record.batchId,
    );
  }

  Future<void> markBulkAttendance({
    required String academyId,
    required String batchId,
    required List<AttendanceRecord> records,
  }) async {
    await _ds.markBulkAttendance(records);
    await loadAttendance(
      academyId: academyId,
      batchId: batchId,
    );
  }
}

final academyAttendanceProvider = StateNotifierProvider<
    AcademyAttendanceNotifier, AsyncValue<List<AttendanceRecord>>>((ref) {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return AcademyAttendanceNotifier(ds);
});

// Coach Providers
final coachAvailabilityProvider =
    FutureProvider.family<List<CoachAvailability>, String>(
        (ref, coachId) async {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return ds.getCoachAvailability(coachId);
});

class CoachNotesNotifier
    extends StateNotifier<AsyncValue<List<CoachSessionNote>>> {
  final PartnerLocalDataSource _ds;
  final String _coachId;

  CoachNotesNotifier(this._ds, this._coachId)
      : super(const AsyncValue.loading()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    try {
      state = const AsyncValue.loading();
      final notes = await _ds.getCoachSessionNotes(_coachId);
      state = AsyncValue.data(notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createNote(CoachSessionNote note) async {
    await _ds.createSessionNote(note);
    await loadNotes();
  }
}

final coachNotesProvider = StateNotifierProvider.family<CoachNotesNotifier,
    AsyncValue<List<CoachSessionNote>>, String>((ref, coachId) {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return CoachNotesNotifier(ds, coachId);
});

final coachEarningsProvider =
    FutureProvider.family<CoachEarningsSummary, String>((ref, coachId) async {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return ds.getCoachEarnings(coachId);
});

// Organizer Providers
final organizerTeamsProvider =
    FutureProvider.family<List<TournamentTeam>, String>(
        (ref, tournamentId) async {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return ds.getTournamentTeams(tournamentId);
});

class OrganizerFixturesNotifier
    extends StateNotifier<AsyncValue<List<TournamentFixture>>> {
  final PartnerLocalDataSource _ds;
  final TournamentFormatEngine _engine;
  final String _tournamentId;
  final TournamentRemoteDataSource? _remoteDs;

  OrganizerFixturesNotifier(this._ds, this._engine, this._tournamentId, [this._remoteDs])
      : super(const AsyncValue.loading()) {
    loadFixtures();
  }

  Future<void> loadFixtures() async {
    try {
      state = const AsyncValue.loading();
      final fixtures = await _ds.getTournamentFixtures(_tournamentId);
      state = AsyncValue.data(fixtures);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> generateRoundRobinFixtures(List<TournamentTeam> teams) async {
    if (_remoteDs != null) {
      try {
        await _remoteDs.generateFixtures(_tournamentId);
      } catch (_) {}
    }
    final generated = _engine.generateRoundRobinFixtures(
      tournamentId: _tournamentId,
      teams: teams,
      startDate: DateTime.now().add(const Duration(days: 1)),
    );
    state = AsyncValue.data(generated);
  }
}

final organizerFixturesProvider = StateNotifierProvider.family<
    OrganizerFixturesNotifier,
    AsyncValue<List<TournamentFixture>>,
    String>((ref, tournamentId) {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  final engine = ref.watch(tournamentFormatEngineProvider);
  final remoteDs = ref.watch(tournamentRemoteDataSourceProvider);
  return OrganizerFixturesNotifier(ds, engine, tournamentId, remoteDs);
});
