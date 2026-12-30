import 'package:emas/bootstrap.dart';
import 'package:emas/core/config/env.dart';
import 'package:emas/core/firebase/firebase_options_prod.dart';

/// Entry point Production.
Future<void> main() => bootstrap(
      Environment.prod,
      firebaseOptions: () => ProdFirebaseOptions.currentPlatform,
    );
