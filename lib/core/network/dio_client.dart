import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/constants/constants.dart';
import 'package:emas/core/network/interceptors/api_envelope_interceptor.dart';
import 'package:emas/core/network/interceptors/auth_interceptor.dart';
import 'package:emas/core/network/interceptors/logging_interceptor.dart';
import 'package:emas/core/network/interceptors/mock_interceptor.dart';
import 'package:emas/core/network/interceptors/retry_interceptor.dart';
import 'package:emas/core/network/interceptors/upload_timeout_interceptor.dart';

@singleton
class DioClient {
  late final Dio _dio;

  DioClient(
    AuthInterceptor authInterceptor,
    LoggingInterceptor loggingInterceptor,
    RetryInterceptor retryInterceptor,
    MockInterceptor mockInterceptor,
    ApiEnvelopeInterceptor envelopeInterceptor,
  ) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(
          milliseconds: Constants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: Constants.receiveTimeout,
        ),
        sendTimeout: const Duration(
          milliseconds: Constants.sendTimeout,
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (AppConfig.apiKey.isNotEmpty) 'apikey': AppConfig.apiKey,
        },
      ),
    );

    _dio.interceptors.addAll([
      // sendTimeout 60 detik untuk endpoint bertanda @Extra({'upload': true}).
      const UploadTimeoutInterceptor(),
      authInterceptor,
      retryInterceptor,
      loggingInterceptor,
      // Setelah logging (log tetap menampilkan body mentah), sebelum mock.
      envelopeInterceptor,
      // Harus paling akhir: lihat dokumentasi MockInterceptor.
      mockInterceptor,
    ]);

    // Request yang diulang (refresh token / retry) memakai Dio yang sama,
    // bukan `Dio()` baru tanpa baseUrl, timeout, dan interceptor.
    authInterceptor.attach(_dio);
    retryInterceptor.attach(_dio);
  }

  Dio get dio => _dio;

  /// Ganti base URL untuk request berikutnya (mis. dari Remote Config).
  void updateBaseUrl(String url) => _dio.options.baseUrl = url;
}
