import 'dart:developer' as developer;

/// Structured logging utility for the application.
///
/// All methods accept positional parameters: (String tag, String message).
/// The [error] method additionally accepts optional named parameters
/// for the error object and stack trace.
class AppLogger {
  AppLogger._();

  /// Logs an informational message.
  static void info(String tag, String message) {
    developer.log(
      message,
      name: tag,
      level: 800, // INFO
    );
  }

  /// Logs an error message with optional error object and stack trace.
  ///
  /// Accepts error and stackTrace as both positional and named parameters
  /// for API flexibility.
  static void error(
    String tag,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    developer.log(
      message,
      name: tag,
      level: 1000, // SEVERE
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs a warning message.
  static void warning(String tag, String message) {
    developer.log(
      message,
      name: tag,
      level: 900, // WARNING
    );
  }

  /// Logs a debug message.
  static void debug(String tag, String message) {
    developer.log(
      message,
      name: tag,
      level: 500, // FINE / DEBUG
    );
  }
}
