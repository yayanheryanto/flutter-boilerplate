import 'package:dio/dio.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';

/// Satu-satunya tempat yang menerjemahkan error teknis menjadi [AppFailure].
///
/// Body error yang dibaca:
/// ```json
/// { "message": "...", "code": "OTP_EXPIRED", "errors": { "field": ["..."] } }
/// ```
/// Format backend asli `{"error": {"code", "message", "errors"}}` dan
/// format FastAPI juga diterima: `{"detail": "..."}`, `{"detail": {message,
/// code, errors}}`, dan validasi `{"detail": [{"loc": [..., "field"], "msg":
/// "..."}]}` (→ `errors` per field).
/// Bila `message` kosong, dipakai pesan bawaan per status (bahasa Indonesia).
class ErrorMapper {
  ErrorMapper._();

  static AppFailure mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();

      case DioExceptionType.connectionError:
        return const NetworkFailure();

      case DioExceptionType.badResponse:
        return _mapResponse(e.response);

      case DioExceptionType.cancel:
        return const UnknownFailure(message: 'Permintaan dibatalkan.');

      default:
        return const UnknownFailure();
    }
  }

  static AppFailure _mapResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = _normalize(response?.data);
    final message = _extractMessage(data);
    final code = _extractCode(data);
    final errors = _extractValidationErrors(data);

    switch (statusCode) {
      case 400:
        // Sebagian backend memakai 400 untuk validasi → tetap tampil per field.
        if (errors != null) {
          return message == null
              ? ValidationFailure(statusCode: 400, code: code, errors: errors)
              : ValidationFailure(message: message, statusCode: 400, code: code, errors: errors);
        }
        return ServerFailure(message: message ?? 'Permintaan tidak valid.', statusCode: 400, code: code);

      case 401:
        return message == null
            ? UnauthorizedFailure(code: code)
            : UnauthorizedFailure(message: message, code: code);

      case 403:
        return message == null ? ForbiddenFailure(code: code) : ForbiddenFailure(message: message, code: code);

      case 404:
        return message == null ? NotFoundFailure(code: code) : NotFoundFailure(message: message, code: code);

      case 409:
        return message == null ? ConflictFailure(code: code) : ConflictFailure(message: message, code: code);

      case 422:
        return message == null
            ? ValidationFailure(code: code, errors: errors)
            : ValidationFailure(message: message, code: code, errors: errors);

      case 429:
        return message == null
            ? TooManyRequestsFailure(code: code)
            : TooManyRequestsFailure(message: message, code: code);

      default:
        if (statusCode != null && statusCode >= 500) {
          // Pesan 5xx dari server bisa berisi detail teknis → pakai pesan umum,
          // kecuali backend sengaja mengirim error ber-`code` untuk user.
          return code != null && message != null
              ? ServerFailure(message: message, statusCode: statusCode, code: code)
              : ServerFailure(statusCode: statusCode, code: code);
        }
        return ServerFailure(
          message: message ?? 'Terjadi kesalahan. Coba lagi.',
          statusCode: statusCode,
          code: code,
        );
    }
  }

  static AppFailure mapException(AppException e) {
    if (e is ServerException) {
      return ServerFailure(message: e.message, statusCode: e.statusCode);
    } else if (e is NetworkException) {
      return NetworkFailure(message: e.message);
    } else if (e is CacheException) {
      return CacheFailure(message: e.message);
    } else if (e is UnauthorizedException) {
      return UnauthorizedFailure(message: e.message);
    } else if (e is NotFoundException) {
      return NotFoundFailure(message: e.message);
    } else if (e is TimeoutException) {
      return const TimeoutFailure();
    }
    return UnknownFailure(message: e.message);
  }

  /// Menyamakan body error backend (`error` objek) & FastAPI (`detail`)
  /// dengan format standar `{message, code, errors}`.
  static dynamic _normalize(dynamic data) {
    if (data is! Map<String, dynamic>) return data;
    // Backend asli: `{"reff_no": ..., "error": {"code": ..., "message": ...}}`.
    final error = data['error'];
    if (error is Map<String, dynamic>) {
      data = {...data, ..._normalize(error) as Map<String, dynamic>}..remove('error');
    }
    if (!data.containsKey('detail')) return data;
    final detail = data['detail'];
    if (detail is String) return {...data, 'message': data['message'] ?? detail};
    if (detail is Map<String, dynamic>) return {...data, ..._normalize(detail) as Map<String, dynamic>};
    if (detail is List) {
      final errors = <String, List<String>>{};
      for (final item in detail.whereType<Map<String, dynamic>>()) {
        final loc = item['loc'];
        final field = loc is List && loc.isNotEmpty ? loc.last.toString() : 'body';
        final msg = item['msg']?.toString();
        if (msg != null && msg.isNotEmpty) (errors[field] ??= []).add(msg);
      }
      return {...data, 'errors': data['errors'] ?? errors};
    }
    return data;
  }

  /// `message` (atau `error`) dari body; `null` bila tidak ada/kosong.
  static String? _extractMessage(dynamic data) {
    if (data is! Map<String, dynamic>) return null;
    final error = data['error'];
    final value = (data['message'] ?? (error is String ? error : null))?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  static String? _extractCode(dynamic data) {
    if (data is! Map<String, dynamic>) return null;
    final value = data['code']?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }

  static Map<String, List<String>>? _extractValidationErrors(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('errors')) {
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        return errors.map((key, value) {
          if (value is List) {
            return MapEntry(key, value.map((e) => e.toString()).toList());
          }
          return MapEntry(key, [value.toString()]);
        });
      }
    }
    return null;
  }
}
