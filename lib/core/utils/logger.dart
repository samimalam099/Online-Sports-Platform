import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

abstract class AppLogger {
  static const List<String> _sensitiveKeys = [
    'password',
    'token',
    'access_token',
    'refresh_token',
    'secret',
    'authorization',
    'card_number',
    'cvv',
  ];

  static void debug(String message,
      {String tag = 'DEBUG', Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.debug, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  static void info(String message,
      {String tag = 'INFO', Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.info, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  static void warning(String message,
      {String tag = 'WARNING', Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  static void error(String message,
      {String tag = 'ERROR', Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message,
        tag: tag, error: error, stackTrace: stackTrace);
  }

  static void _log(
    LogLevel level,
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kReleaseMode && level == LogLevel.debug) return;

    final sanitizedMessage = _sanitize(message);
    final formattedMessage =
        '[${level.name.toUpperCase()}] [$tag] $sanitizedMessage';

    developer.log(
      formattedMessage,
      name: 'SportsPlatform',
      level: _levelToInt(level),
      error: error,
      stackTrace: stackTrace,
    );
  }

  static String _sanitize(String input) {
    var output = input;
    for (final key in _sensitiveKeys) {
      final regex = RegExp(
          '("$key"|\\b$key\\b)\\s*[:=]\\s*["\']?([^"\'\\s,]+)["\']?',
          caseSensitive: false);
      output = output.replaceAllMapped(
          regex, (match) => '${match.group(1)}: "***REDACTED***"');
    }
    return output;
  }

  static int _levelToInt(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }
}
