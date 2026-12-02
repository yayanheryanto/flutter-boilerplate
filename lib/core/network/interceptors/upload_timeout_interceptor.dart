import 'package:dio/dio.dart';

import 'package:emas/core/constants/constants.dart';

/// Memperpanjang `sendTimeout` untuk request yang mengunggah data besar
/// (mis. foto KTP base64), agar tidak gagal di jaringan lambat.
///
/// Tandai endpoint Retrofit dengan:
/// ```dart
/// @Extra({UploadTimeoutInterceptor.key: true})
/// ```
/// `sendTimeout` lalu menjadi [Constants.uploadSendTimeout]; request lain
/// tetap memakai [Constants.sendTimeout].
class UploadTimeoutInterceptor extends Interceptor {
  const UploadTimeoutInterceptor();

  static const String key = 'upload';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[key] == true) {
      options.sendTimeout = const Duration(milliseconds: Constants.uploadSendTimeout);
    }
    handler.next(options);
  }
}
