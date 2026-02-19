import 'package:flutter/foundation.dart';

class Logger {
  void info(String message) {
    print('INFO: $message');
  }

  void warning(String message) {
    print('WARNING: $message');
  }

  void error(String message, {dynamic error}) {
    print('ERROR: $message');
    if (error != null) {
      print('Error details: $error');
    }
  }

  void debug(String message) {
    if (kDebugMode) {
      print('DEBUG: $message');
    }
  }
}
