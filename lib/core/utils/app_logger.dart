import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static const String _tag = 'InterviewTask';

  static void debug(String message, [Object? data]) {
    if (kDebugMode) {
      debugPrint('[$_tag] DEBUG: $message${data != null ? ' | $data' : ''}');
    }
  }

  static void info(String message, [Object? data]) {
    if (kDebugMode) {
      debugPrint('[$_tag] INFO: $message${data != null ? ' | $data' : ''}');
    }
  }

  static void warning(String message, [Object? data]) {
    if (kDebugMode) {
      debugPrint('[$_tag] WARN: $message${data != null ? ' | $data' : ''}');
    }
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[$_tag] ERROR: $message | $error');
      if (stackTrace != null) {
        debugPrint(stackTrace.toString());
      }
    }
  }
}
