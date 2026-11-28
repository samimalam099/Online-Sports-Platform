import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../academies/presentation/providers/academy_providers.dart';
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
  try {
    final remote = ref.watch(academyRemoteDataSourceProvider);
    final rawList = await remote.fetchAcademyMemberships(academyId);
    if (rawList.isNotEmpty) {
      return rawList.map((m) {
        final user = m['user'] is Map ? m['user'] as Map : {};
        final statusStr = m['status']?.toString().toUpperCase() ?? '';
        final status = (statusStr == 'APPROVED' || statusStr == 'ACTIVE')
            ? MembershipStatus.active
            : (statusStr == 'REJECTED' || statusStr == 'CANCELLED')
                ? MembershipStatus.cancelled
                : MembershipStatus.pending;

        return AcademyMembership(
          id: (m['id'] ?? '').toString(),
          academyId: (m['academyId'] ?? academyId).toString(),
          playerId: (m['userId'] ?? m['playerId'] ?? '').toString(),
          playerName: (user['name'] ?? m['userName'] ?? 'Player').toString(),
          batchId: (m['batchId'] ?? m['sessionId'] ?? 'batch_1').toString(),
          status: status,
          joinedAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
          membershipType: (m['planName'] ?? 'Monthly Training').toString(),
        );
      }).toList();
    }
  } catch (_) {}
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return ds.getAcademyMemberships(academyId);
});

class AcademyBatchesNotifier extends StateNotifier<AsyncValue<List<Batch>>> {
  final PartnerLocalDataSource _ds;
  final String _academyId;
  final Ref _ref;

  AcademyBatchesNotifier(this._ds, this._academyId, this._ref)
      : super(const AsyncValue.loading()) {
    loadBatches();
  }

  Future<void> loadBatches() async {
    try {
      state = const AsyncValue.loading();
      try {
        final apiClient = _ref.read(apiClientProvider);
        final res = await apiClient.get('/academies/$_academyId/sessions');
        final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
        if (raw.isNotEmpty) {
          final batches = raw.map((item) {
            final m = Map<String, dynamic>.from(item as Map);
            return Batch(
              id: (m['id'] ?? '').toString(),
              academyId: _academyId,
              sportId: (m['sportId'] ?? 'cricket').toString(),
              name: (m['name'] ?? m['title'] ?? 'Training Batch').toString(),
              capacity: (m['capacity'] as num?)?.toInt() ?? 20,
              currentEnrollment: (m['currentEnrollment'] as num?)?.toInt() ?? (m['enrolledCount'] as num?)?.toInt() ?? 0,
              schedule: (m['schedule'] ?? '${m['startTime'] ?? "06:00"} - ${m['endTime'] ?? "08:00"}').toString(),
              priceInRupees: (m['price'] as num?)?.toDouble() ?? (m['fee'] as num?)?.toDouble() ?? 3000.0,
            );
          }).toList();
          state = AsyncValue.data(batches);
          return;
        }
      } catch (_) {}

      final batches = await _ds.getAcademyBatches(_academyId);
      state = AsyncValue.data(batches);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createBatch(Batch batch) async {
    try {
      final apiClient = _ref.read(apiClientProvider);
      await apiClient.post('/academies/$_academyId/sessions', data: {
        'name': batch.name,
        'sportId': batch.sportId,
        'capacity': batch.capacity,
        'fee': batch.priceInRupees,
        'schedule': batch.schedule,
      });
    } catch (_) {
      await _ds.createBatch(batch);
    }
    await loadBatches();
  }
}

final academyBatchesProvider = StateNotifierProvider.family<
    AcademyBatchesNotifier, AsyncValue<List<Batch>>, String>((ref, academyId) {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return AcademyBatchesNotifier(ds, academyId, ref);
});

class AcademyAttendanceNotifier
    extends StateNotifier<AsyncValue<List<AttendanceRecord>>> {
  final PartnerLocalDataSource _ds;

  final Ref? _ref;

  AcademyAttendanceNotifier(this._ds, [this._ref]) : super(const AsyncValue.loading());

  Future<void> loadAttendance({
    required String academyId,
    required String batchId,
  }) async {
    try {
      state = const AsyncValue.loading();
      final r = _ref;
      if (r != null) {
        try {
          final apiClient = r.read(apiClientProvider);
          final res = await apiClient.get('/academies/$academyId/sessions/$batchId/attendance');
          final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
          if (raw.isNotEmpty) {
            final records = raw.map((item) {
              final m = Map<String, dynamic>.from(item as Map);
              final statusStr = (m['status'] ?? 'PRESENT').toString().toLowerCase();
              final status = statusStr == 'absent'
                  ? AttendanceStatus.absent
                  : (statusStr == 'late'
                      ? AttendanceStatus.late
                      : (statusStr == 'excused' ? AttendanceStatus.excused : AttendanceStatus.present));
              return AttendanceRecord(
                id: (m['id'] ?? 'att_${m['playerId']}').toString(),
                academyId: academyId,
                batchId: batchId,
                playerId: (m['playerId'] ?? '').toString(),
                sessionId: batchId,
                status: status,
                markedAt: DateTime.tryParse(m['markedAt']?.toString() ?? '') ?? DateTime.now(),
                markedBy: (m['markedBy'] ?? 'Coach/Admin').toString(),
              );
            }).toList();
            state = AsyncValue.data(records);
            return;
          }
        } catch (_) {}
      }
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
    final r = _ref;
    if (r != null) {
      try {
        final apiClient = r.read(apiClientProvider);
        await apiClient.post(
          '/academies/${record.academyId}/sessions/${record.batchId}/attendance',
          data: {
            'records': [
              {
                'playerId': record.playerId,
                'status': record.status.name.toUpperCase(),
                'markedBy': record.markedBy,
              }
            ]
          },
        );
      } catch (_) {}
    }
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
    final r = _ref;
    if (r != null) {
      try {
        final apiClient = r.read(apiClientProvider);
        await apiClient.post(
          '/academies/$academyId/sessions/$batchId/attendance',
          data: {
            'records': records
                .map((r) => {
                      'playerId': r.playerId,
                      'status': r.status.name.toUpperCase(),
                      'markedBy': r.markedBy,
                    })
                .toList(),
          },
        );
      } catch (_) {}
    }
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
  return AcademyAttendanceNotifier(ds, ref);
});

// Coach Providers
final coachAvailabilityProvider =
    FutureProvider.family<List<CoachAvailability>, String>(
        (ref, coachId) async {
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/coaches/$coachId/availability');
    final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
    if (raw.isNotEmpty) {
      return raw.map((item) {
        final m = Map<String, dynamic>.from(item as Map);
        return CoachAvailability(
          id: (m['id'] ?? '').toString(),
          coachId: coachId,
          dayOfWeek: (m['dayOfWeek'] as num?)?.toInt() ?? 1,
          startTime: (m['startTime'] ?? '07:00').toString(),
          endTime: (m['endTime'] ?? '19:00').toString(),
          status: m['isAvailable'] != false ? AvailabilityStatus.available : AvailabilityStatus.unavailable,
        );
      }).toList();
    }
  } catch (_) {}
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return ds.getCoachAvailability(coachId);
});

class CoachNotesNotifier
    extends StateNotifier<AsyncValue<List<CoachSessionNote>>> {
  final PartnerLocalDataSource _ds;
  final String _coachId;

  final Ref? _ref;

  CoachNotesNotifier(this._ds, this._coachId, [this._ref])
      : super(const AsyncValue.loading()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    try {
      state = const AsyncValue.loading();
      final r = _ref;
      if (r != null) {
        try {
          final apiClient = r.read(apiClientProvider);
          final res = await apiClient.get('/coaches/$_coachId/notes');
          final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
          if (raw.isNotEmpty) {
            final notes = raw.map<CoachSessionNote>((item) {
              final m = Map<String, dynamic>.from(item as Map);
              final date = DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now();
              return CoachSessionNote(
                id: (m['id'] ?? '').toString(),
                coachId: (m['coachId'] ?? _coachId).toString(),
                playerId: (m['playerId'] ?? '').toString(),
                bookingId: (m['bookingId'] ?? '').toString(),
                notes: (m['notes'] ?? m['content'] ?? m['title'] ?? '').toString(),
                createdAt: date,
                updatedAt: date,
              );
            }).toList();
            state = AsyncValue.data(notes);
            return;
          }
        } catch (_) {}
      }
      final notes = await _ds.getCoachSessionNotes(_coachId);
      state = AsyncValue.data(notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createNote(CoachSessionNote note) async {
    final r = _ref;
    if (r != null) {
      try {
        final apiClient = r.read(apiClientProvider);
        await apiClient.post(
          '/coaches/$_coachId/notes',
          data: {
            'notes': note.notes,
            'playerId': note.playerId,
            'bookingId': note.bookingId,
          },
        );
      } catch (_) {}
    }
    await _ds.createSessionNote(note);
    await loadNotes();
  }
}

final coachNotesProvider = StateNotifierProvider.family<CoachNotesNotifier,
    AsyncValue<List<CoachSessionNote>>, String>((ref, coachId) {
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return CoachNotesNotifier(ds, coachId, ref);
});

final coachEarningsProvider =
    FutureProvider.family<CoachEarningsSummary, String>((ref, coachId) async {
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/coaches/me/payments');
    final data = res is Map && res['data'] is Map ? res['data'] as Map : (res is Map ? res : {});
    if (data.isNotEmpty) {
      final gross = (data['totalEarnings'] as num?)?.toDouble() ?? 0.0;
      final platformFee = (data['platformFee'] as num?)?.toDouble() ?? (gross * 0.1);
      return CoachEarningsSummary(
        grossAmount: gross,
        platformFee: platformFee,
        netAmount: gross - platformFee,
        period: (data['period'] ?? 'This Month').toString(),
      );
    }
  } catch (_) {}
  final ds = ref.watch(partnerLocalDataSourceProvider);
  return ds.getCoachEarnings(coachId);
});

// Organizer Providers
final organizerTeamsProvider =
    FutureProvider.family<List<TournamentTeam>, String>(
        (ref, tournamentId) async {
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get('/tournaments/$tournamentId/approved-teams');
    final raw = res is Map && res['data'] is List ? res['data'] as List : (res is List ? res : []);
    if (raw.isNotEmpty) {
      return raw.map((item) {
        final m = Map<String, dynamic>.from(item as Map);
        return TournamentTeam(
          id: (m['id'] ?? '').toString(),
          tournamentId: tournamentId,
          name: (m['name'] ?? m['teamName'] ?? 'Team').toString(),
          captainId: (m['captainId'] ?? m['captainUserId'] ?? '').toString(),
          logo: m['logo']?.toString(),
          status: (m['status'] ?? 'active').toString(),
          createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
        );
      }).toList();
    }
  } catch (_) {}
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
      if (_remoteDs != null) {
        try {
          final remoteFixtures = await _remoteDs.getTournamentFixtures(_tournamentId);
          if (remoteFixtures.isNotEmpty) {
            final mapped = remoteFixtures.map((f) => TournamentFixture(
              id: f.id,
              tournamentId: f.tournamentId ?? _tournamentId,
              round: f.round.index + 1,
              matchId: f.id,
              teamA: f.teamAName,
              teamB: f.teamBName,
              scheduledAt: DateTime.tryParse(f.scheduledDate) ?? DateTime.now(),
              venueId: f.venueName,
              status: f.status.name.toLowerCase(),
            )).toList();
            state = AsyncValue.data(mapped);
            return;
          }
        } catch (_) {}
      }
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
