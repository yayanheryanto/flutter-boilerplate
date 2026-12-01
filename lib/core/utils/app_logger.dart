import 'package:logger/logger.dart';

import 'package:emas/core/config/app_config.dart';

class AppLogger {
  AppLogger._();

  /// `true` = log debug hanya berisi request & response HTTP ([network]);
  /// log lain (BLOC, FCM, Analytics, error repository, dll.) tidak dicetak.
  /// Ubah ke `false` bila butuh log lengkap saat debugging.
  static const bool networkOnly = true;

  static Logger? _logger;
  static Logger? _networkLogger;

  /// Logger ringkas untuk HTTP: tanpa stack trace pemanggil.
  static Logger get _network {
    _networkLogger ??= Logger(
      printer: PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 0,
        dateTimeFormat: DateTimeFormat.onlyTime,
        lineLength: 100,
        // Tanpa kode warna ANSI (tampil sebagai karakter aneh di sebagian
        // console) dan tanpa emoji level; penanda ada di pesan.
        colors: false,
        printEmojis: false,
      ),
      filter: AppConfig.isLoggingEnabled ? ProductionFilter() : null,
      level: Level.debug,
    );
    return _networkLogger!;
  }

  /// Log request / response HTTP. Satu-satunya log yang tampil bila
  /// [networkOnly] aktif.
  static void network(String message, {bool isError = false}) {
    if (!AppConfig.isLoggingEnabled) return;
    isError ? _network.w(message) : _network.d(message);
  }

  static Logger get _instance {
    _logger ??= Logger(
      printer: PrettyPrinter(
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      ),
      filter: AppConfig.isLoggingEnabled ? ProductionFilter() : null,
      level: _mapLogLevel(AppConfig.logLevel),
    );
    return _logger!;
  }

  static Level _mapLogLevel(LogLevel level) {
    switch (level) {
      case LogLevel.verbose:
        return Level.trace;
      case LogLevel.debug:
        return Level.debug;
      case LogLevel.info:
        return Level.info;
      case LogLevel.warning:
        return Level.warning;
      case LogLevel.error:
        return Level.error;
    }
  }

  static void v(String message, {String? tag}) {
    if (networkOnly) return;
    _instance.t(tag != null ? '[$tag] $message' : message);
  }

  static void d(String message, {String? tag}) {
    if (networkOnly) return;
    _instance.d(tag != null ? '[$tag] $message' : message);
  }

  static void i(String message, {String? tag}) {
    if (networkOnly) return;
    _instance.i(tag != null ? '[$tag] $message' : message);
  }

  static void w(String message, {String? tag}) {
    if (networkOnly) return;
    _instance.w(tag != null ? '[$tag] $message' : message);
  }

  static void e(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (networkOnly) return;
    _instance.e(
      tag != null ? '[$tag] $message' : message,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
