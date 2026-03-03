import 'dart:developer' as developer;

/// Lightweight logging and metrics helper for Xploria.
class Logger {
  static void info(String message, {String? tag}) {
    developer.log(message, name: tag ?? 'xplorias.info');
  }

  static void warn(String message, {String? tag}) {
    developer.log(message, name: tag ?? 'xplorias.warn');
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    developer.log(
      message,
      error: error,
      stackTrace: stackTrace,
      name: tag ?? 'xplorias.error',
    );
  }
}

/// Simple in-memory metrics collector used for retry/failure metrics.
class Metrics {
  static final Map<String, int> _counters = <String, int>{};

  /// Increment a counter by [by]. Thread-safe enough for simple use.
  static void increment(String key, [int by = 1]) {
    _counters[key] = (_counters[key] ?? 0) + by;
  }

  /// Set a metric to a value.
  static void set(String key, int value) {
    _counters[key] = value;
  }

  /// Read a metric value (0 if missing).
  static int get(String key) => _counters[key] ?? 0;

  /// Snapshot of current metrics.
  static Map<String, int> snapshot() => Map<String, int>.from(_counters);
}
