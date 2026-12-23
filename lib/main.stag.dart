import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:emas/app/app.dart';
import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/config/env.dart';
import 'package:emas/core/config/remote_config_setup.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/network/security/trusted_certificates.dart';
import 'package:emas/core/firebase/firebase_options_staging.dart';
import 'package:emas/core/firebase/notification_service.dart';
import 'package:emas/core/services/health_service.dart';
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

  const env = Environment.stag;
  AppConfig.initialize(env);

  if (AppConfig.isFirebaseEnabled) {
    await Firebase.initializeApp(
      options: StagingFirebaseOptions.currentPlatform,
    );
  }

  // Root CA tambahan (DigiCert G5) sebelum HttpClient/Dio pertama dibuat.
  await TrustedCertificates.install();

  await configureDependencies(env.name);

  await getIt<NotificationService>().initialize();
  // Remote Config (base URL, feature flag) sebelum request pertama.
  await setupRemoteConfig();
  await initializeDateFormatting('id_ID');
  // Server hidup? Selama dicek, splash native tetap tampil. Gagal → router
  // membuka halaman "Server Sedang Dalam Perbaikan".
  await getIt<HealthService>().check();

  Bloc.observer = AppBlocObserver();

  runApp(const App());
}
