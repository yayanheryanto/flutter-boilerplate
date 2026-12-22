import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/network/interceptors/logging_interceptor.dart';

/// Cek apakah server backend hidup lewat `GET /health` (root host, lihat
/// `AppConfig.healthUrl`).
///
/// Dipanggil sekali saat aplikasi dibuka (sebelum `runApp`) dan dari tombol
/// "Coba Lagi" di halaman gangguan. Selalu ke jaringan (tanpa mock):
/// HTTP 2xx dalam [timeout] = hidup; selain itu = gangguan.
@lazySingleton
class HealthService {
  static const timeout = Duration(seconds: 5);

  final LoggingInterceptor _logging;
  bool _isServerDown = false;

  HealthService(this._logging);

  /// Hasil cek terakhir; dibaca router untuk mengarahkan ke halaman gangguan.
  bool get isServerDown => _isServerDown;

  /// `true` bila server hidup (atau cek dimatikan lewat
  /// `AppConfig.checkServerHealth`).
  Future<bool> check() async {
    if (!AppConfig.checkServerHealth) {
      _isServerDown = false;
      return true;
    }

    final dio = Dio(
      BaseOptions(
        connectTimeout: timeout,
        receiveTimeout: timeout,
        sendTimeout: timeout,
        headers: {if (AppConfig.apiKey.isNotEmpty) 'apikey': AppConfig.apiKey},
      ),
    )..interceptors.add(_logging);

    var isUp = false;
    try {
      final response = await dio.get<dynamic>(AppConfig.healthUrl);
      final status = response.statusCode ?? 0;
      isUp = status >= 200 && status < 300;
    } catch (_) {
      isUp = false;
    } finally {
      dio.close();
    }

    _isServerDown = !isUp;
    return isUp;
  }
}
