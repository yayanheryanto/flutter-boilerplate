import 'package:go_router/go_router.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/stream_test/presentation/pages/stream_test_page.dart';

/// Hanya terdaftar di flavor dev.
final List<RouteBase> streamTestRoutes = [
  if (AppConfig.isDev)
    GoRoute(
      path: AppRoutes.streamTest,
      name: 'stream-test',
      builder: (context, state) => const StreamTestPage(),
    ),
];
