import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

/// Centralized logger — messages tagged with [APP] show up as "I/flutter" in logcat.
/// Filter with: adb logcat -s flutter:V *:S
class AppLogger {
  AppLogger._();

  static void action(String message) {
    if (kDebugMode) {
      dev.log('[ACTION] $message', name: 'UniApp');
    }
  }

  static void api(String message) {
    if (kDebugMode) {
      dev.log('[API] $message', name: 'UniApp');
    }
  }

  static void error(String message, [Object? error, StackTrace? stack]) {
    if (kDebugMode) {
      dev.log('[ERROR] $message', name: 'UniApp', error: error, stackTrace: stack);
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      dev.log('[INFO] $message', name: 'UniApp');
    }
  }
}
