import 'package:flutter/foundation.dart';

/// Minimal local logger that avoids leaking customer data or secrets.
abstract final class AppLogger {
  static void info(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[Tijori][$tag] $message');
    }
  }

  static void warn(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[Tijori][WARN][$tag] $message');
    }
  }

  static void error(String tag, String message, [Object? err]) {
    if (kDebugMode) {
      debugPrint('[Tijori][ERR][$tag] $message${err == null ? '' : ' ($err)'}');
    }
  }
}
