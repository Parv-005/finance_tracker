import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error }

class AppLogger {
  final String _tag;

  AppLogger(this._tag);

  void debug(String message, [Object? error]) {
    _log(LogLevel.debug, message, error);
  }

  void info(String message, [Object? error]) {
    _log(LogLevel.info, message, error);
  }

  void warning(String message, [Object? error]) {
    _log(LogLevel.warning, message, error);
  }

  void error(String message, [Object? error]) {
    _log(LogLevel.error, message, error);
  }

  void _log(LogLevel level, String message, [Object? error]) {
    final prefix = level.name.toUpperCase();
    final logMessage = '[$prefix][$_tag] $message';
    if (error != null) {
      developer.log('$logMessage\n${error.toString()}');
    } else {
      developer.log(logMessage);
    }
  }
}
