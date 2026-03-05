import 'dart:developer' as developer;

/// Simple logger utility for the app
class AppLogger {
  final String name;
  static bool _enabled = true;

  AppLogger(this.name);

  static void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  void info(String message) {
    if (_enabled) {
      developer.log('[$name] ℹ️ $message', name: name);
    }
  }

  void warning(String message) {
    if (_enabled) {
      developer.log('[$name] ⚠️ $message', name: name);
    }
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (_enabled) {
      developer.log(
        '[$name] ❌ $message',
        name: name,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void debug(String message) {
    if (_enabled) {
      developer.log('[$name] 🐛 $message', name: name);
    }
  }

  void success(String message) {
    if (_enabled) {
      developer.log('[$name] ✅ $message', name: name);
    }
  }
}
