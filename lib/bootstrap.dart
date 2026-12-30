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
import 'package:emas/core/firebase/notification_service.dart';
import 'package:emas/core/services/health_service.dart';
import 'package:emas/core/utils/app_bloc_observer.dart';

/// Semua langkah startup, dipakai ketiga entry point (`main.dev.dart`,
/// `main.stag.dart`, `main.dart`). Langkah baru cukup ditambahkan di sini.
///
/// [firebaseOptions] berupa fungsi agar hanya dibaca bila Firebase aktif.
Future<void> bootstrap(
  Environment env, {
  required FirebaseOptions Function() firebaseOptions,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  AppConfig.initialize(env);

  if (AppConfig.isFirebaseEnabled) {
    await Firebase.initializeApp(options: firebaseOptions());
  }

  // Root CA tambahan (DigiCert G5) sebelum HttpClient/Dio pertama dibuat.
  await TrustedCertificates.install();

  await configureDependencies(env.name);

  await getIt<NotificationService>().initialize();
  // Remote Config (base URL, feature flag) sebelum request pertama.
  await setupRemoteConfig();
  await initializeDateFormatting('id_ID');
  // Server hidup? Selama dicek, splash native tetap tampil. Gagal → router
  // membuka halaman "Yah, Ada Gangguan Sebentar".
  await getIt<HealthService>().check();

  Bloc.observer = AppBlocObserver();

  runApp(const App());
}
