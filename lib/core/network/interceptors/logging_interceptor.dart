import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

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
    AppLogger.network(
      'REQUEST ${options.method} ${options.uri}\n'
      'Headers: ${options.headers}\n'
      'Body: ${_shorten(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    AppLogger.network(
      'RESPONSE ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri}\n'
      'Body: ${_shorten(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.network(
      'RESPONSE ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.method} ${err.requestOptions.uri}\n'
      'Body: ${_shorten(err.response?.data) ?? err.message}',
      isError: true,
    );
    handler.next(err);
  }
}
