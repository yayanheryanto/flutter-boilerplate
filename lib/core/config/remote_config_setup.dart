import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/firebase/remote_config_service.dart';
import 'package:emas/core/network/dio_client.dart';

/// Siapkan Remote Config dan terapkan nilai yang dibutuhkan sejak start.
/// Dipanggil sekali di `main*.dart` setelah `configureDependencies`.
///
/// Base URL dibekukan untuk satu sesi: memakai nilai aktif saat ini, hasil
/// fetch baru berlaku di pembukaan aplikasi berikutnya. Mengganti server di
/// tengah sesi bisa mencampur request & token antar server.
Future<void> setupRemoteConfig() async {
  final remoteConfig = getIt<RemoteConfigService>();
  await remoteConfig.initialize();

  AppConfig.setBaseUrl(remoteConfig.baseUrl);
  getIt<DioClient>().updateBaseUrl(AppConfig.baseUrl);
}
