import 'dart:convert';
import 'dart:io' show Directory, File, Platform;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../network/dio_client.dart';
import '../providers/core_providers.dart';

const String kXlsxMimeType =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

enum ExcelExportPhase {
  idle,
  generating,
  downloading,
  success,
  empty,
  error,
}

class ExcelExportResult {
  final File? file;
  final Uint8List? bytes;
  final String filename;
  final int byteLength;

  const ExcelExportResult({
    this.file,
    this.bytes,
    required this.filename,
    required this.byteLength,
  });

  String get formattedSize {
    if (byteLength < 1024) return '$byteLength B';
    if (byteLength < 1024 * 1024) {
      return '${(byteLength / 1024).toStringAsFixed(1)} KB';
    }
    return '${(byteLength / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

class ExcelExportException implements Exception {
  final String message;
  final int? statusCode;

  const ExcelExportException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

final excelExportServiceProvider = Provider<ExcelExportService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ExcelExportService(dioClient);
});

class ExcelExportService {
  static const _tempFolderName = 'playxera_exports';
  static const _staleAge = Duration(minutes: 15);

  final DioClient _dioClient;

  ExcelExportService(this._dioClient);

  Future<Directory> _getCleanTempDir() async {
    Directory base;
    try {
      base = await getTemporaryDirectory();
    } catch (_) {
      // Fallback when path_provider native plugin isn't registered yet (e.g. before full rebuild)
      base = Directory.systemTemp;
    }
    final dir = Directory('${base.path}${Platform.pathSeparator}$_tempFolderName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    } else {
      // Sweep stale temporary exports so files never accumulate on device.
      final now = DateTime.now();
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.toLowerCase().endsWith('.xlsx')) {
          try {
            final stat = await entity.stat();
            if (now.difference(stat.modified) > _staleAge) {
              await entity.delete();
            }
          } catch (_) {}
        }
      }
    }
    return dir;
  }

  String _sanitizeFilename(String raw, String fallback) {
    final trimmed = raw.trim().replaceAll('"', '');
    final base = trimmed.split(RegExp(r'[/\\]')).last;
    final cleaned = base
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_')
        .replaceAll(RegExp(r'^[_.-]+|[_.-]+$'), '');
    final name = cleaned.isEmpty ? fallback : cleaned;
    return name.toLowerCase().endsWith('.xlsx') ? name : '$name.xlsx';
  }

  String _extractFilename(Headers headers, String fallback) {
    final disposition = headers.value('content-disposition') ?? '';
    final match = RegExp(
      r'''filename\*?=(?:UTF-8'')?["']?([^"';]+)''',
      caseSensitive: false,
    ).firstMatch(disposition);
    if (match != null && match.group(1) != null) {
      return _sanitizeFilename(Uri.decodeComponent(match.group(1)!), fallback);
    }
    return _sanitizeFilename(fallback, 'playxera_export.xlsx');
  }

  String _extractErrorMessage(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    if (data is List<int> && data.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(data));
        if (decoded is Map && decoded['message'] != null) {
          final msg = decoded['message'];
          return msg is List ? msg.join(', ') : msg.toString();
        }
      } catch (_) {}
    } else if (data is Map && data['message'] != null) {
      final msg = data['message'];
      return msg is List ? msg.join(', ') : msg.toString();
    }
    if (status == 401) return 'Session expired. Please sign in again.';
    if (status == 403) return 'You are not authorized to export this report.';
    if (status == 404) return 'No matching records found for this export.';
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Export timed out. Please try a narrower date range.';
    }
    return 'Failed to download Excel report. Please try again.';
  }

  Future<ExcelExportResult> downloadReport({
    required String endpoint,
    required String fallbackFilename,
    Map<String, dynamic>? queryParameters,
    void Function(ExcelExportPhase phase)? onPhaseChanged,
    void Function(int received, int total)? onProgress,
  }) async {
    final cleanParams = <String, dynamic>{};
    queryParameters?.forEach((k, v) {
      if (v != null && v.toString().trim().isNotEmpty) {
        cleanParams[k] = v;
      }
    });

    onPhaseChanged?.call(ExcelExportPhase.generating);

    try {
      final response = await _dioClient.dio.get<List<int>>(
        endpoint,
        queryParameters: cleanParams.isEmpty ? null : cleanParams,
        options: Options(
          responseType: ResponseType.bytes,
          headers: const {'Accept': kXlsxMimeType},
        ),
        onReceiveProgress: (received, total) {
          if (received > 0) {
            onPhaseChanged?.call(ExcelExportPhase.downloading);
          }
          onProgress?.call(received, total);
        },
      );

      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ExcelExportException(
          'No records found to generate the Excel report.',
        );
      }

      // Verify XLSX (ZIP) magic bytes PK\x03\x04 so HTML/JSON errors are never saved as .xlsx
      final isZip = bytes.length >= 4 &&
          bytes[0] == 0x50 &&
          bytes[1] == 0x4B;
      if (!isZip) {
        String msg = 'Server returned an unexpected file format.';
        try {
          final decoded = jsonDecode(utf8.decode(bytes));
          if (decoded is Map && decoded['message'] != null) {
            msg = decoded['message'].toString();
          }
        } catch (_) {}
        throw ExcelExportException(msg);
      }

      final filename = _extractFilename(response.headers, fallbackFilename);

      // Web has no dart:io filesystem: keep bytes in memory for XFile.fromData download.
      if (kIsWeb) {
        return ExcelExportResult(
          bytes: Uint8List.fromList(bytes),
          filename: filename,
          byteLength: bytes.length,
        );
      }

      final dir = await _getCleanTempDir();
      final file = File('${dir.path}${Platform.pathSeparator}$filename');
      await file.writeAsBytes(bytes, flush: true);

      return ExcelExportResult(
        file: file,
        filename: filename,
        byteLength: bytes.length,
      );
    } on DioException catch (e) {
      throw ExcelExportException(
        _extractErrorMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Exports already-loaded table rows as a styled Excel (.xlsx) via backend
  /// ExcelBuilderService so column widths & borders auto-fit (zero `########`).
  /// Falls back to UTF-8 CSV if the backend endpoint is unreachable.
  Future<void> exportRowsAsCsv({
    required String filename,
    required List<String> headers,
    required List<List<Object?>> rows,
    String? title,
  }) async {
    final baseName = filename
        .replaceAll(RegExp(r'\.(xlsx|csv)$', caseSensitive: false), '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_');

    try {
      final response = await _dioClient.dio.post<List<int>>(
        '/exports/table',
        data: {
          'title': title ?? baseName.replaceAll('_', ' ').toUpperCase(),
          'filename': baseName,
          'headers': headers,
          'rows': rows,
        },
        options: Options(
          responseType: ResponseType.bytes,
          headers: const {'Accept': kXlsxMimeType},
        ),
      );
      final xlsxBytes = response.data;
      if (xlsxBytes != null &&
          xlsxBytes.length >= 4 &&
          xlsxBytes[0] == 0x50 &&
          xlsxBytes[1] == 0x4B) {
        final xlsxName = '$baseName.xlsx';
        if (kIsWeb) {
          await XFile.fromData(
            Uint8List.fromList(xlsxBytes),
            name: xlsxName,
            mimeType: kXlsxMimeType,
          ).saveTo(xlsxName);
          return;
        }
        final dir = await _getCleanTempDir();
        final file = File('${dir.path}${Platform.pathSeparator}$xlsxName');
        await file.writeAsBytes(xlsxBytes, flush: true);
        try {
          await Share.shareXFiles(
            [XFile(file.path, mimeType: kXlsxMimeType)],
            text: 'Playxera Excel Export: $xlsxName',
            subject: xlsxName,
          );
        } finally {
          await cleanupTempFile(file);
        }
        return;
      }
    } catch (_) {
      // Fall back to CSV if backend /exports/table is unavailable
    }

    String csvCell(Object? value) {
      var s = value?.toString() ?? '';
      if (RegExp(r'^[=+\-@\t\r]').hasMatch(s)) s = "'$s";
      if (s.contains('"') || s.contains(',') || s.contains('\n')) {
        s = '"${s.replaceAll('"', '""')}"';
      }
      return s;
    }

    final buffer = StringBuffer()..write('\uFEFF'); // UTF-8 BOM for Excel
    buffer.writeln(headers.map(csvCell).join(','));
    for (final row in rows) {
      buffer.writeln(row.map(csvCell).join(','));
    }

    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));
    final safeName = '$baseName.csv';

    if (kIsWeb) {
      await XFile.fromData(
        bytes,
        name: safeName,
        mimeType: 'text/csv;charset=utf-8',
      ).saveTo(safeName);
      return;
    }

    final dir = await _getCleanTempDir();
    final file = File('${dir.path}${Platform.pathSeparator}$safeName');
    await file.writeAsBytes(bytes, flush: true);
    try {
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        text: 'Playxera Export: $safeName',
        subject: safeName,
      );
    } finally {
      await cleanupTempFile(file);
    }
  }

  /// Opens the platform share/save sheet (or browser download on Web) without
  /// requiring broad storage permissions.
  Future<void> shareOrSave(ExcelExportResult result) async {
    if (kIsWeb && result.bytes != null) {
      await XFile.fromData(
        result.bytes!,
        name: result.filename,
        mimeType: kXlsxMimeType,
      ).saveTo(result.filename);
      return;
    }

    await Share.shareXFiles(
      [XFile(result.file!.path, mimeType: kXlsxMimeType)],
      text: 'Playxera Excel Export: ${result.filename}',
      subject: result.filename,
    );
  }

  Future<void> cleanupTempFile(File? file) async {
    if (kIsWeb || file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
