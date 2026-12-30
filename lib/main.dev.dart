import 'package:emas/bootstrap.dart';
import 'package:emas/core/config/env.dart';
import 'package:emas/core/firebase/firebase_options_dev.dart';

/// Entry point Development.
Future<void> main() => bootstrap(
      Environment.dev,
      firebaseOptions: () => DevFirebaseOptions.currentPlatform,
    );
