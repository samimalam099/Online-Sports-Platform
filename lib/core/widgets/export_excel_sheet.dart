import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../network/api_endpoints.dart';
import '../services/excel_export_service.dart';

enum ExportDashboardRole { organizer, groundOwner, academyOwner }

class ExportEntityOption {
  final String id;
  final String label;

  const ExportEntityOption({required this.id, required this.label});
}

class _ReportOption {
  final String id;
  final String title;
  final String subtitle;

  const _ReportOption(this.id, this.title, this.subtitle);
}

const List<String> _organizerSports = [
  'cricket',
  'football',
  'kabaddi',
  'badminton',
  'volleyball',
  'basketball',
  'tennis',
  'table-tennis',
  'hockey',
  'handball',
  'rugby',
  'kho-kho',
  'squash',
  'pickleball',
  'padel',
  'boxing',
  'mma',
  'wrestling',
  'esports',
];

class ExcelExportSheet extends ConsumerStatefulWidget {
  final ExportDashboardRole role;
  final List<ExportEntityOption> grounds;
  final List<ExportEntityOption> academies;
  final String? initialGroundId;
  final String? initialAcademyId;

  const ExcelExportSheet({
    super.key,
    required this.role,
    this.grounds = const [],
    this.academies = const [],
    this.initialGroundId,
    this.initialAcademyId,
  });

  static Future<void> show(
    BuildContext context, {
    required ExportDashboardRole role,
    List<ExportEntityOption> grounds = const [],
    List<ExportEntityOption> academies = const [],
    String? initialGroundId,
    String? initialAcademyId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExcelExportSheet(
        role: role,
        grounds: grounds,
        academies: academies,
        initialGroundId: initialGroundId,
        initialAcademyId: initialAcademyId,
      ),
    );
  }

  @override
  ConsumerState<ExcelExportSheet> createState() => _ExcelExportSheetState();
}

class _ExcelExportSheetState extends ConsumerState<ExcelExportSheet> {
  late String _selectedReportId;
  String _selectedSport = 'cricket';
  String? _selectedGroundId;
  String? _selectedAcademyId;
  String? _bookingStatus;
  String? _paymentStatus;
  String _attendanceMode = 'range'; // 'range' | 'date' | 'month'
  DateTime? _fromDate;
  DateTime? _toDate;
  DateTime? _singleDate;
  final _batchCtrl = TextEditingController();
  late final ExcelExportService _exportService;

  ExcelExportPhase _phase = ExcelExportPhase.idle;
  String? _errorMessage;
  ExcelExportResult? _result;

  @override
  void initState() {
    super.initState();
    _exportService = ref.read(excelExportServiceProvider);
    _selectedReportId = _reportOptions.first.id;
    _selectedGroundId = widget.initialGroundId ??
        (widget.grounds.length == 1 ? widget.grounds.first.id : null);
    _selectedAcademyId = widget.initialAcademyId ??
        (widget.academies.isNotEmpty ? widget.academies.first.id : null);
  }

  @override
  void dispose() {
    final fileToClean = _result?.file;
    _batchCtrl.dispose();
    if (fileToClean != null) {
      // Safe cleanup using cached service reference (avoids using ref after dispose).
      _exportService.cleanupTempFile(fileToClean);
    }
    super.dispose();
  }

  List<_ReportOption> get _reportOptions {
    switch (widget.role) {
      case ExportDashboardRole.organizer:
        return const [
          _ReportOption(
            'org_sport',
            'Sport-wise Report (3 Sheets)',
            'Team Registration, Player List, Match Results',
          ),
          _ReportOption(
            'org_tournaments',
            'Tournaments Overview',
            'All authorized tournaments with registration & match counts',
          ),
        ];
      case ExportDashboardRole.groundOwner:
        return const [
          _ReportOption(
            'go_full',
            'Complete Ground Bookings Report',
            'Bookings, Player Details, Schedules, Payments, Cancellations',
          ),
          _ReportOption(
            'go_schedule',
            'Date-wise & Time Slot Schedule',
            'Daily summary and slot-by-slot schedule',
          ),
          _ReportOption(
            'go_payments',
            'Payment & Cancellation Report',
            'Total, paid, pending, refunds & transaction refs',
          ),
          _ReportOption(
            'go_grounds',
            'My Grounds Overview',
            'All authorized venues, rates & summary metrics',
          ),
        ];
      case ExportDashboardRole.academyOwner:
        return const [
          _ReportOption(
            'ao_full',
            'Complete Academy Report',
            'Students, Daily/Batch Attendance, Bookings & Payments',
          ),
          _ReportOption(
            'ao_academies',
            'My Academies Overview',
            'All authorized academies, active students & coaches',
          ),
        ];
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({required bool isStart, bool isSingle = false}) async {
    final initial = isSingle
        ? (_singleDate ?? DateTime.now())
        : isStart
            ? (_fromDate ?? DateTime.now().subtract(const Duration(days: 30)))
            : (_toDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isSingle) {
        _singleDate = picked;
      } else if (isStart) {
        _fromDate = picked;
      } else {
        _toDate = picked;
      }
    });
  }

  Future<void> _startExport() async {
    final service = ref.read(excelExportServiceProvider);
    final oldFile = _result?.file;
    setState(() {
      _phase = ExcelExportPhase.generating;
      _errorMessage = null;
      _result = null;
    });
    if (oldFile != null) {
      await service.cleanupTempFile(oldFile);
    }

    String endpoint;
    String fallbackName;
    final params = <String, dynamic>{};

    switch (_selectedReportId) {
      case 'org_sport':
        endpoint = ApiEndpoints.exportOrganizerSportReport
            .replaceAll('{sport}', Uri.encodeComponent(_selectedSport));
        fallbackName = 'organizer_${_selectedSport}_report.xlsx';
        break;
      case 'org_tournaments':
        endpoint = ApiEndpoints.exportOrganizerTournaments;
        fallbackName = 'organizer_tournaments.xlsx';
        break;
      case 'go_full':
        endpoint = ApiEndpoints.exportGroundOwnerBookings;
        fallbackName = 'ground_bookings_report.xlsx';
        break;
      case 'go_schedule':
        endpoint = ApiEndpoints.exportGroundOwnerSchedule;
        fallbackName = 'ground_schedule_report.xlsx';
        break;
      case 'go_payments':
        endpoint = ApiEndpoints.exportGroundOwnerPayments;
        fallbackName = 'ground_payments_report.xlsx';
        break;
      case 'go_grounds':
        endpoint = ApiEndpoints.exportGroundOwnerGrounds;
        fallbackName = 'ground_owner_venues.xlsx';
        break;
      case 'ao_full':
        if (_selectedAcademyId == null || _selectedAcademyId!.isEmpty) {
          setState(() {
            _phase = ExcelExportPhase.error;
            _errorMessage = 'Please select an academy to export.';
          });
          return;
        }
        endpoint = ApiEndpoints.exportAcademyReport
            .replaceAll('{id}', Uri.encodeComponent(_selectedAcademyId!));
        fallbackName = 'academy_report.xlsx';
        break;
      case 'ao_academies':
      default:
        endpoint = ApiEndpoints.exportAcademyOwnerAcademies;
        fallbackName = 'academy_overview.xlsx';
        break;
    }

    if (widget.role == ExportDashboardRole.groundOwner &&
        _selectedReportId != 'go_grounds') {
      if (_selectedGroundId != null) params['groundId'] = _selectedGroundId;
      if (_bookingStatus != null) params['status'] = _bookingStatus;
      if (_paymentStatus != null) params['paymentStatus'] = _paymentStatus;
    }

    if (widget.role == ExportDashboardRole.academyOwner &&
        _selectedReportId == 'ao_full') {
      if (_attendanceMode == 'date' && _singleDate != null) {
        params['date'] = _formatDate(_singleDate!);
      } else if (_attendanceMode == 'month' && _singleDate != null) {
        params['month'] =
            '${_singleDate!.year.toString().padLeft(4, '0')}-${_singleDate!.month.toString().padLeft(2, '0')}';
      } else {
        if (_fromDate != null) params['fromDate'] = _formatDate(_fromDate!);
        if (_toDate != null) params['toDate'] = _formatDate(_toDate!);
      }
      final batch = _batchCtrl.text.trim();
      if (batch.isNotEmpty) params['batchId'] = batch;
    } else if (_selectedReportId != 'go_grounds' &&
        _selectedReportId != 'ao_academies') {
      if (_fromDate != null) params['fromDate'] = _formatDate(_fromDate!);
      if (_toDate != null) params['toDate'] = _formatDate(_toDate!);
    }

    try {
      final result = await service.downloadReport(
        endpoint: endpoint,
        fallbackFilename: fallbackName,
        queryParameters: params,
        onPhaseChanged: (phase) {
          if (mounted) setState(() => _phase = phase);
        },
      );
      if (!mounted) {
        await service.cleanupTempFile(result.file);
        return;
      }
      setState(() {
        _result = result;
        _phase = ExcelExportPhase.success;
      });
    } on ExcelExportException catch (e) {
      if (!mounted) return;
      final isEmpty = e.message.toLowerCase().contains('no records');
      setState(() {
        _phase = isEmpty ? ExcelExportPhase.empty : ExcelExportPhase.error;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = ExcelExportPhase.error;
        _errorMessage = 'Export error: $e';
      });
    }
  }

  String get _headerTitle {
    switch (widget.role) {
      case ExportDashboardRole.organizer:
        return 'Export Organizer Excel';
      case ExportDashboardRole.groundOwner:
        return 'Export Ground Owner Excel';
      case ExportDashboardRole.academyOwner:
        return 'Export Academy Excel';
    }
  }

  bool get _isBusy =>
      _phase == ExcelExportPhase.generating ||
      _phase == ExcelExportPhase.downloading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.table_chart_rounded,
                    color: AppColors.primaryGreen, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _headerTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Report selector
            DropdownButtonFormField<String>(
              value: _selectedReportId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Select Report',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: _reportOptions
                  .map((r) => DropdownMenuItem(
                        value: r.id,
                        child: Text(r.title, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: _isBusy
                  ? null
                  : (v) {
                      if (v != null) setState(() => _selectedReportId = v);
                    },
            ),
            const SizedBox(height: 6),
            Text(
              _reportOptions
                  .firstWhere((r) => r.id == _selectedReportId)
                  .subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            // Organizer sport selector
            if (widget.role == ExportDashboardRole.organizer &&
                _selectedReportId == 'org_sport') ...[
              DropdownButtonFormField<String>(
                value: _selectedSport,
                decoration: const InputDecoration(
                  labelText: 'Sport',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: _organizerSports
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.replaceAll('-', ' ').toUpperCase()),
                        ))
                    .toList(),
                onChanged: _isBusy
                    ? null
                    : (v) {
                        if (v != null) setState(() => _selectedSport = v);
                      },
              ),
              const SizedBox(height: 12),
            ],

            // Ground Owner selectors
            if (widget.role == ExportDashboardRole.groundOwner &&
                _selectedReportId != 'go_grounds') ...[
              DropdownButtonFormField<String?>(
                value: _selectedGroundId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Ground (Optional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Authorized Grounds'),
                  ),
                  ...widget.grounds.map((g) => DropdownMenuItem<String?>(
                        value: g.id,
                        child: Text(g.label, overflow: TextOverflow.ellipsis),
                      )),
                ],
                onChanged: _isBusy
                    ? null
                    : (v) => setState(() => _selectedGroundId = v),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      value: _bookingStatus,
                      decoration: const InputDecoration(
                        labelText: 'Booking Status',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All')),
                        DropdownMenuItem(value: 'CONFIRMED', child: Text('Confirmed')),
                        DropdownMenuItem(value: 'COMPLETED', child: Text('Completed')),
                        DropdownMenuItem(value: 'PENDING', child: Text('Pending')),
                        DropdownMenuItem(value: 'CANCELLED', child: Text('Cancelled')),
                      ],
                      onChanged: _isBusy
                          ? null
                          : (v) => setState(() => _bookingStatus = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      value: _paymentStatus,
                      decoration: const InputDecoration(
                        labelText: 'Payment Status',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('All')),
                        DropdownMenuItem(value: 'SUCCESS', child: Text('Paid')),
                        DropdownMenuItem(value: 'PENDING', child: Text('Pending')),
                        DropdownMenuItem(value: 'REFUNDED', child: Text('Refunded')),
                        DropdownMenuItem(value: 'UNRECORDED', child: Text('Unrecorded')),
                      ],
                      onChanged: _isBusy
                          ? null
                          : (v) => setState(() => _paymentStatus = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // Academy Owner selectors
            if (widget.role == ExportDashboardRole.academyOwner &&
                _selectedReportId == 'ao_full') ...[
              DropdownButtonFormField<String>(
                value: _selectedAcademyId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Select Academy',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: widget.academies
                    .map((a) => DropdownMenuItem(
                          value: a.id,
                          child: Text(a.label, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: _isBusy
                    ? null
                    : (v) => setState(() => _selectedAcademyId = v),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _attendanceMode,
                decoration: const InputDecoration(
                  labelText: 'Attendance Filter Mode',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: 'range', child: Text('Custom Date Range')),
                  DropdownMenuItem(value: 'date', child: Text('Single Date')),
                  DropdownMenuItem(value: 'month', child: Text('Monthly Report')),
                ],
                onChanged: _isBusy
                    ? null
                    : (v) {
                        if (v != null) setState(() => _attendanceMode = v);
                      },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _batchCtrl,
                enabled: !_isBusy,
                decoration: const InputDecoration(
                  labelText: 'Batch / Session ID (Optional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Date pickers
            if (_selectedReportId != 'go_grounds' &&
                _selectedReportId != 'ao_academies') ...[
              if (widget.role == ExportDashboardRole.academyOwner &&
                  _selectedReportId == 'ao_full' &&
                  _attendanceMode != 'range')
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    _singleDate == null
                        ? (_attendanceMode == 'month'
                            ? 'Pick Month Date'
                            : 'Pick Date')
                        : (_attendanceMode == 'month'
                            ? '${_singleDate!.year}-${_singleDate!.month.toString().padLeft(2, '0')}'
                            : _formatDate(_singleDate!)),
                  ),
                  onPressed: _isBusy
                      ? null
                      : () => _pickDate(isStart: true, isSingle: true),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range_rounded, size: 16),
                        label: Text(
                          _fromDate == null ? 'From Date' : _formatDate(_fromDate!),
                        ),
                        onPressed:
                            _isBusy ? null : () => _pickDate(isStart: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range_rounded, size: 16),
                        label: Text(
                          _toDate == null ? 'To Date' : _formatDate(_toDate!),
                        ),
                        onPressed:
                            _isBusy ? null : () => _pickDate(isStart: false),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 14),
            ],

            // Status Banner
            if (_isBusy)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _phase == ExcelExportPhase.downloading
                          ? 'Downloading Excel file...'
                          : 'Generating report from MySQL...',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),

            if (_phase == ExcelExportPhase.error ||
                _phase == ExcelExportPhase.empty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_phase == ExcelExportPhase.empty
                          ? Colors.orange
                          : Colors.red)
                      .withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _errorMessage ?? 'Could not export report.',
                  style: TextStyle(
                    color: _phase == ExcelExportPhase.empty
                        ? Colors.orange.shade800
                        : Colors.red.shade700,
                    fontSize: 13,
                  ),
                ),
              ),

            if (_phase == ExcelExportPhase.success && _result != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryGreen.withAlpha(80),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: AppColors.primaryGreen, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Excel Ready',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_result!.filename} (${_result!.formattedSize})',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text('Save / Open / Share'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () =>
                          ref.read(excelExportServiceProvider).shareOrSave(_result!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ] else
              ElevatedButton.icon(
                icon: const Icon(Icons.download_rounded, size: 18),
                label: Text(_isBusy ? 'Please wait...' : 'Generate & Export Excel'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: _isBusy ? null : _startExport,
              ),
          ],
        ),
      ),
    );
  }
}
