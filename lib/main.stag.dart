import 'package:emas/bootstrap.dart';
import 'package:emas/core/config/env.dart';
import 'package:emas/core/firebase/firebase_options_staging.dart';

/// Entry point Staging.
Future<void> main() => bootstrap(
      Environment.stag,
      firebaseOptions: () => StagingFirebaseOptions.currentPlatform,
    );
