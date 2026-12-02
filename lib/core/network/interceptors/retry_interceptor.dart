import 'dart:math';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Mengulang request yang gagal karena gangguan sementara.
///
/// Aturan (best practice retry):
/// - **Semua method** — hanya bila request belum sampai ke server:
///   `connectionError` & `connectionTimeout`. Aman untuk POST karena server
///   belum memproses apa pun.
/// - **Hanya GET/HEAD** (idempotent) — juga `receiveTimeout` dan respons
///   502/503/504/429. POST tidak diulang di sini karena server mungkin sudah
///   memproses (mis. submit KYC terkirim dua kali).
/// - 4xx lain, 500, `sendTimeout`, dan batal → tidak diulang.
/// - Maksimal [_maxRetries] kali dengan exponential backoff + jitter
///   (±0,5 s → ±1 s), agar banyak klien tidak me-retry serentak.
/// - 429 mengikuti header `Retry-After` (detik); bila lebih lama dari
///   [_maxRetryAfter], tidak diulang.
@singleton
class RetryInterceptor extends Interceptor {
  static const int _maxRetries = 2;
  static const Duration _baseDelay = Duration(milliseconds: 500);
  static const Duration _maxRetryAfter = Duration(seconds: 10);
  static const String _retryCountKey = 'retryCount';

  static const Set<String> _idempotentMethods = {'GET', 'HEAD'};
  static const Set<int> _retryableStatus = {429, 502, 503, 504};

  final Random _random = Random();

  /// Dio utama (diset oleh `DioClient`) — request yang diulang tetap
  /// melewati semua interceptor & konfigurasi timeout yang sama.
  Dio? _dio;

  void attach(Dio dio) => _dio = dio;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final retryCount = options.extra[_retryCountKey] as int? ?? 0;
    final dio = _dio;

    if (dio == null || retryCount >= _maxRetries || !_isRetryable(err)) {
      handler.next(err);
      return;
    }

    final delay = _delayFor(err, retryCount);
    if (delay == null) {
      handler.next(err);
      return;
    }

    options.extra[_retryCountKey] = retryCount + 1;
    await Future<void>.delayed(delay);

    try {
      final response = await dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  bool _isRetryable(DioException err) {
    final options = err.requestOptions;

    // Body stream / multipart tidak bisa dikirim ulang.
    if (options.data is FormData || options.data is Stream) return false;

    switch (err.type) {
      // Request belum sampai ke server → aman untuk semua method.
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
        return true;
      case DioExceptionType.receiveTimeout:
        return _isIdempotent(options);
      case DioExceptionType.badResponse:
        return _isIdempotent(options) && _retryableStatus.contains(err.response?.statusCode);
      case DioExceptionType.sendTimeout:
      // Respons sudah diterima tapi gagal diolah (transformer) → hasilnya
      // akan sama bila diulang.
      case DioExceptionType.transformTimeout:
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return false;
    }
  }

  bool _isIdempotent(RequestOptions options) => _idempotentMethods.contains(options.method.toUpperCase());

  /// Jeda sebelum percobaan ke-(retryCount + 1); `null` = jangan diulang.
  Duration? _delayFor(DioException err, int retryCount) {
    if (err.response?.statusCode == 429) {
      final retryAfter = _parseRetryAfter(err.response?.headers.value('retry-after'));
      if (retryAfter != null) return retryAfter <= _maxRetryAfter ? retryAfter : null;
    }
    // 500 ms, 1000 ms, … + jitter 0–50%.
    final backoff = _baseDelay * pow(2, retryCount).toInt();
    final jitter = Duration(milliseconds: _random.nextInt(backoff.inMilliseconds ~/ 2 + 1));
    return backoff + jitter;
  }

  /// `Retry-After` berupa detik (mis. `"5"`); format tanggal HTTP diabaikan.
  static Duration? _parseRetryAfter(String? value) {
    final seconds = int.tryParse(value?.trim() ?? '');
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }
}
