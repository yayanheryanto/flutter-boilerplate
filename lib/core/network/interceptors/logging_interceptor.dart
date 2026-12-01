import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/utils/app_logger.dart';

@singleton
class LoggingInterceptor extends Interceptor {
  /// String lebih panjang dari ini (mis. foto base64) dipotong di log agar
  /// log tidak membengkak dan data sensitif (foto KTP) tidak tercetak utuh.
  static const int _maxValueLength = 200;

  static Object? _shorten(Object? data) => switch (data) {
        final String s when s.length > _maxValueLength =>
          '${s.substring(0, 40)}…(${s.length} karakter)',
        final Map<dynamic, dynamic> m => m.map((k, v) => MapEntry(k, _shorten(v))),
        final List<dynamic> l => l.map(_shorten).toList(),
        _ => data,
      };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (AppConfig.isLoggingEnabled) {
      AppLogger.d(
        '→ ${options.method} ${options.uri}\n'
        'Headers: ${options.headers}\n'
        'Data: ${_shorten(options.data)}',
        tag: 'HTTP',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (AppConfig.isLoggingEnabled) {
      AppLogger.d(
        '← ${response.statusCode} ${response.requestOptions.uri}\n'
        'Data: ${_shorten(response.data)}',
        tag: 'HTTP',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (AppConfig.isLoggingEnabled) {
      AppLogger.e(
        '✗ ${err.response?.statusCode} ${err.requestOptions.uri}\n'
        'Error: ${err.message}\n'
        'Response: ${err.response?.data}',
        tag: 'HTTP',
        error: err,
      );
    }
    handler.next(err);
  }
}
