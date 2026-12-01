import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/utils/app_logger.dart';

/// Log request & response HTTP dalam format yang mudah dibaca:
///
/// ```
/// ➡️ REQUEST #3  POST /kyc/bank/inquiry
/// URL     : https://api.example.com/kyc/bank/inquiry
/// Headers :
///   Authorization: Bearer eyJhbGciOiJIUzI1…(masked)
/// Body    :
///   {
///     "nik": "3174015503950001",
///     "bank_code": "009"
///   }
/// ```
///
/// ```
/// ✅ RESPONSE #3  200  POST /kyc/bank/inquiry  (1215 ms)
/// Body    :
///   { ... }
/// ```
/// Nomor `#n` memasangkan request dengan response-nya.
@singleton
class LoggingInterceptor extends Interceptor {
  /// String lebih panjang dari ini (mis. foto base64) dipotong di log agar
  /// log tidak membengkak dan data sensitif (foto KTP) tidak tercetak utuh.
  static const int _maxValueLength = 200;

  static const String _idKey = '_log_id';
  static const String _startKey = '_log_start';
  static const JsonEncoder _json = JsonEncoder.withIndent('  ');

  /// Header yang nilainya disamarkan.
  static const Set<String> _sensitiveHeaders = {'authorization', 'cookie', 'x-api-key'};

  /// Header standar yang tidak perlu ditampilkan.
  static const Set<String> _hiddenHeaders = {'content-type', 'accept', 'content-length'};

  int _counter = 0;

  static Object? _shorten(Object? data) => switch (data) {
        final String s when s.length > _maxValueLength =>
          '${s.substring(0, 40)}…(${s.length} karakter)',
        final Map<dynamic, dynamic> m => m.map((k, v) => MapEntry(k.toString(), _shorten(v))),
        final List<dynamic> l => l.map(_shorten).toList(),
        _ => data,
      };

  /// Body sebagai JSON berindentasi; selain JSON pakai `toString()`.
  static String _formatBody(Object? data) {
    if (data == null || (data is String && data.isEmpty)) return '  -';
    final Object? value = data is FormData
        ? {
            'fields': {for (final f in data.fields) f.key: f.value},
            'files': [for (final f in data.files) '${f.key}: ${f.value.filename}'],
          }
        : data;
    String text;
    try {
      text = _json.convert(_shorten(value));
    } on Object {
      text = _shorten(value).toString();
    }
    return text.split('\n').map((line) => '  $line').join('\n');
  }

  static String _formatHeaders(Map<String, dynamic> headers) {
    final lines = <String>[
      for (final MapEntry(:key, :value) in headers.entries)
        if (!_hiddenHeaders.contains(key.toLowerCase()))
          '  $key: ${_sensitiveHeaders.contains(key.toLowerCase()) ? _mask(value) : value}',
    ];
    return lines.isEmpty ? '  -' : lines.join('\n');
  }

  static String _mask(Object? value) {
    final s = value?.toString() ?? '';
    return s.length <= 20 ? '***' : '${s.substring(0, 20)}…(masked)';
  }

  static String _title(RequestOptions o) => '${o.method} ${o.uri.path}';

  static String _elapsed(RequestOptions o) {
    final start = o.extra[_startKey];
    return start is int ? '  (${DateTime.now().millisecondsSinceEpoch - start} ms)' : '';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final id = ++_counter;
    options.extra[_idKey] = id;
    options.extra[_startKey] = DateTime.now().millisecondsSinceEpoch;

    AppLogger.network(
      '➡️ REQUEST #$id  ${_title(options)}\n'
      'URL     : ${options.uri}\n'
      'Headers :\n${_formatHeaders(options.headers)}\n'
      'Body    :\n${_formatBody(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final o = response.requestOptions;
    AppLogger.network(
      '✅ RESPONSE #${o.extra[_idKey] ?? '-'}  ${response.statusCode}  ${_title(o)}${_elapsed(o)}\n'
      'Body    :\n${_formatBody(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    final status = err.response?.statusCode?.toString() ?? err.type.name;
    AppLogger.network(
      '❌ RESPONSE #${o.extra[_idKey] ?? '-'}  $status  ${_title(o)}${_elapsed(o)}\n'
      '${err.response == null ? 'Error   : ${err.message ?? err.error}' : 'Body    :\n${_formatBody(err.response?.data)}'}',
      isError: true,
    );
    handler.next(err);
  }
}
