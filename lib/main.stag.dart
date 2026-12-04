import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:emas/app/app.dart';
import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/config/env.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/network/security/trusted_certificates.dart';
import 'package:emas/core/firebase/firebase_options_staging.dart';
import 'package:emas/core/firebase/firebase_services.dart';
import 'package:emas/core/firebase/notification_service.dart';
import 'package:emas/core/network/dio_client.dart';
import 'package:emas/core/utils/app_bloc_observer.dart';

/// Entry point Staging.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize environment
  const env = Environment.stag;
  AppConfig.initialize(env);

  // Initialize Firebase
  if (AppConfig.isFirebaseEnabled) {
    await Firebase.initializeApp(
      options: StagingFirebaseOptions.currentPlatform,
    );
  }

  // Root CA tambahan (DigiCert G5) sebelum HttpClient/Dio pertama dibuat.
  await TrustedCertificates.install();

  // Configure dependency injection
  await configureDependencies(env.name);

  // Initialize notification service
  await getIt<NotificationService>().initialize();
  final remoteConfig = getIt<RemoteConfigService>();
  await remoteConfig.initialize();
  // Base URL dari Remote Config (nilai aktif saat ini; hasil fetch baru
  // berlaku di pembukaan aplikasi berikutnya).
  getIt<DioClient>().updateBaseUrl(
    AppConfig.applyRemoteBaseUrl(remoteConfig.getString(RemoteConfigKeys.baseUrl)),
  );
  await initializeDateFormatting('id_ID');

  Bloc.observer = AppBlocObserver();

  runApp(const App());
}
