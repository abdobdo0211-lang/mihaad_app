import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 100,
      colors: false,
      printEmojis: false,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static void debug(String message, [Object? data]) {
    _logger.d(data == null ? message : '$message\n$data');
  }

  static void info(String message, [Object? data]) {
    _logger.i(data == null ? message : '$message\n$data');
  }

  static void warning(String message, [Object? data]) {
    _logger.w(data == null ? message : '$message\n$data');
  }

  static void error(String message, Object error, [StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}
