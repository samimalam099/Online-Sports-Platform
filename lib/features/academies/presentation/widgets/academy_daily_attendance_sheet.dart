import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/services/excel_export_service.dart';
import '../../../../core/widgets/export_excel_sheet.dart';

class AcademyDailyAttendanceSheet extends ConsumerStatefulWidget {
  final List<ExportEntityOption> academies;
  final String? initialAcademyId;

  const AcademyDailyAttendanceSheet({
    super.key,
    required this.academies,
    this.initialAcademyId,
  });

  static Future<void> show(
    BuildContext context, {
    required List<ExportEntityOption> academies,
    String? initialAcademyId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AcademyDailyAttendanceSheet(
        academies: academies,
        initialAcademyId: initialAcademyId,
      ),
    );
  }

  @override
  ConsumerState<AcademyDailyAttendanceSheet> createState() =>
      _AcademyDailyAttendanceSheetState();
}

class _StudentRow {
  final String playerId;
  final String playerCode;
  final String name;
  final String mobile;
  final String sportId;
  final String sportName;
  final String planName;
  String status = 'PRESENT'; // 'PRESENT' | 'ABSENT' | 'LATE'
  String remarks = '';

  _StudentRow({
    required this.playerId,
    required this.playerCode,
    required this.name,
    required this.mobile,
    this.sportId = '',
    this.sportName = '',
    this.planName = '',
  });
}

class _SessionOption {
  final String id;
  final String label;
  final String sportId;

  const _SessionOption({
    required this.id,
    required this.label,
    this.sportId = '',
  });
}

class _AcademyDailyAttendanceSheetState
    extends ConsumerState<AcademyDailyAttendanceSheet> {
  String? _academyId;
  String? _sessionId;
  DateTime _selectedDate = DateTime.now();

  List<_SessionOption> _sessions = [];
  List<_StudentRow> _allStudents = [];
  List<_StudentRow> get _students {
    if (_sessionId == null) return _allStudents;
    final activeSession = _sessions.where((s) => s.id == _sessionId).firstOrNull;
    if (activeSession == null || activeSession.sportId.isEmpty) {
      return _allStudents;
    }
    final matching = _allStudents
        .where((st) => st.sportId == activeSession.sportId)
        .toList();
    // Show students enrolled in the selected batch's sport; if none match strictly, fall back to all academy students.
    return matching.isNotEmpty ? matching : _allStudents;
  }
  bool _loading = false;
  bool _saving = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _academyId = widget.initialAcademyId ??
        (widget.academies.isNotEmpty ? widget.academies.first.id : null);
    if (_academyId != null) {
      _loadAcademyData(_academyId!);
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadAcademyData(String academyId) async {
    setState(() {
      _loading = true;
      _statusMessage = null;
      _isError = false;
      _sessions = [];
      _allStudents = [];
      _sessionId = null;
    });

    final dio = ref.read(dioClientProvider).dio;
    try {
      final results = await Future.wait([
        dio.get('/academies/$academyId/sessions'),
        dio.get('/academies/$academyId/members'),
      ]);

      final rawSessions = _extractList(results[0].data);
      final sessions = rawSessions
          .map((s) => _SessionOption(
                id: s['id']?.toString() ?? '',
                label:
                    '${s['title'] ?? 'Batch'} (${s['startTime'] ?? ''}-${s['endTime'] ?? ''})',
                sportId: s['sportId']?.toString() ?? '',
              ))
          .where((s) => s.id.isNotEmpty)
          .toList();

      final rawMembers = _extractList(results[1].data);
      final students = <_StudentRow>[];
      for (final m in rawMembers) {
        final player = m['player'] is Map ? m['player'] as Map : const {};
        final user = player['user'] is Map ? player['user'] as Map : const {};
        final sport = m['sport'] is Map ? m['sport'] as Map : const {};
        final pid = m['playerId']?.toString() ?? player['id']?.toString() ?? '';
        if (pid.isEmpty) continue;
        students.add(_StudentRow(
          playerId: pid,
          playerCode: player['playerCode']?.toString() ?? '',
          name: user['name']?.toString() ?? 'Student',
          mobile: user['mobile']?.toString() ?? '',
          sportId: m['sportId']?.toString() ?? sport['id']?.toString() ?? '',
          sportName: sport['name']?.toString() ?? '',
          planName: m['planName']?.toString() ?? '',
        ));
      }

      if (!mounted) return;
      setState(() {
        _sessions = sessions;
        _sessionId = sessions.isNotEmpty ? sessions.first.id : null;
        _allStudents = students;
        _loading = false;
      });

      if (_sessionId != null) {
        await _loadExistingAttendance(academyId, _sessionId!);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _statusMessage = 'Failed to load academy data: $e';
        _isError = true;
      });
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic body) {
    if (body is List) {
      return body.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (body is Map) {
      final inner = body['data'];
      if (inner is List) {
        return inner.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }
    return const [];
  }

  Future<void> _loadExistingAttendance(String academyId, String sessionId) async {
    try {
      final dio = ref.read(dioClientProvider).dio;
      final res = await dio.get('/academies/$academyId/sessions/$sessionId/attendance');
      final rows = _extractList(res.data);
      final dateStr = _formatDate(_selectedDate);
      final byPlayer = <String, Map<String, dynamic>>{};
      for (final r in rows) {
        if ((r['attendanceDate']?.toString() ?? dateStr) == dateStr) {
          final pid = r['playerId']?.toString() ?? '';
          if (pid.isNotEmpty) byPlayer[pid] = r;
        }
      }
      if (!mounted) return;
      setState(() {
        for (final s in _students) {
          final existing = byPlayer[s.playerId];
          if (existing != null) {
            s.status = (existing['status']?.toString() ?? 'PRESENT').toUpperCase();
            s.remarks = existing['remarks']?.toString() ?? '';
          }
        }
      });
    } catch (_) {
      // Table may not be migrated yet; keep default statuses
    }
  }

  Future<void> _saveAttendance() async {
    if (_academyId == null || _sessionId == null || _students.isEmpty) {
      setState(() {
        _statusMessage = 'Select an academy, batch, and ensure students exist.';
        _isError = true;
      });
      return;
    }

    setState(() {
      _saving = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final dio = ref.read(dioClientProvider).dio;
      final dateStr = _formatDate(_selectedDate);
      await dio.post(
        '/academies/$_academyId/sessions/$_sessionId/attendance',
        data: {
          'records': _students
              .map((s) => {
                    'playerId': s.playerId,
                    'playerName': s.name,
                    'status': s.status,
                    'remarks': s.remarks,
                    'attendanceDate': dateStr,
                  })
              .toList(),
        },
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _statusMessage = 'Attendance saved for $dateStr (${_students.length} students)';
        _isError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _statusMessage = 'Save failed: $e';
        _isError = true;
      });
    }
  }

  Future<void> _downloadSheet() async {
    if (_students.isEmpty) {
      setState(() {
        _statusMessage = 'No student attendance records to download.';
        _isError = true;
      });
      return;
    }

    final academyName = widget.academies
        .firstWhere((a) => a.id == _academyId,
            orElse: () => const ExportEntityOption(id: '', label: 'Academy'))
        .label;
    final batchName = _sessions
        .firstWhere((s) => s.id == _sessionId,
            orElse: () => const _SessionOption(id: '', label: 'Batch'))
        .label;
    final dateStr = _formatDate(_selectedDate);

    try {
      await ref.read(excelExportServiceProvider).exportRowsAsCsv(
            title: '$academyName — Attendance ($dateStr)',
            filename: 'academy_attendance_$dateStr',
            headers: const [
              'Date',
              'Academy',
              'Batch',
              'Player Code',
              'Student Name',
              'Mobile',
              'Status',
            ],
            rows: _students
                .map((s) => [
                      dateStr,
                      academyName,
                      batchName,
                      s.playerCode,
                      s.name,
                      s.mobile,
                      s.status,
                    ])
                .toList(),
          );
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Downloaded academy_attendance_$dateStr.xlsx';
        _isError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Download failed: $e';
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateStr = _formatDate(_selectedDate);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.fact_check_rounded,
                  color: AppColors.primaryGreen, size: 22),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Daily Attendance',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download'),
                onPressed: _loading ? null : _downloadSheet,
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Selectors row
          if (widget.academies.isNotEmpty)
            DropdownButtonFormField<String>(
              value: _academyId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Academy',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: widget.academies
                  .map((a) => DropdownMenuItem(
                        value: a.id,
                        child: Text(a.label, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null && v != _academyId) {
                  setState(() => _academyId = v);
                  _loadAcademyData(v);
                }
              },
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_rounded, size: 15),
                  label: Text(dateStr),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                      if (_academyId != null && _sessionId != null) {
                        await _loadExistingAttendance(_academyId!, _sessionId!);
                      }
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _sessionId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Batch',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: _sessions
                      .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(s.label, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    setState(() => _sessionId = v);
                    if (v != null && _academyId != null) {
                      _loadExistingAttendance(_academyId!, v);
                    }
                  },
                ),
              ),
            ],
          ),

          if (_statusMessage != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: (_isError ? Colors.red : AppColors.primaryGreen)
                    .withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _statusMessage!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _isError ? Colors.red.shade700 : AppColors.primaryGreen,
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),
          const Divider(height: 1),

          // Student Attendance List
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _students.isEmpty
                    ? const Center(
                        child: Text(
                          'No enrolled students found for this academy yet.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _students.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, idx) {
                          final s = _students[idx];
                          return ListTile(
                            dense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            title: Text(
                              s.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              [
                                if (s.playerCode.isNotEmpty) s.playerCode
                                else if (s.mobile.isNotEmpty) s.mobile,
                                if (s.sportName.isNotEmpty) s.sportName,
                                if (s.planName.isNotEmpty) s.planName,
                              ].join(' • '),
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: ['PRESENT', 'ABSENT', 'LATE'].map((st) {
                                final selected = s.status == st;
                                final color = st == 'PRESENT'
                                    ? AppColors.primaryGreen
                                    : st == 'ABSENT'
                                        ? Colors.red
                                        : Colors.orange;
                                return Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: ChoiceChip(
                                    label: Text(
                                      st[0],
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: selected ? Colors.white : color,
                                      ),
                                    ),
                                    selected: selected,
                                    showCheckmark: false,
                                    selectedColor: color,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) =>
                                        setState(() => s.status = st),
                                  ),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
          ),

          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded, size: 18),
              label: Text(_saving ? 'Saving...' : 'Save Attendance'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: (_saving || _loading || _students.isEmpty)
                  ? null
                  : _saveAttendance,
            ),
          ),
        ],
      ),
    );
  }
}
