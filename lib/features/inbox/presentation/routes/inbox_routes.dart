import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/inbox/presentation/pages/notification_detail_page.dart';
import 'package:emas/features/inbox/presentation/pages/notification_page.dart';

/// Route fitur notifikasi. Digabungkan oleh `AppRouter`.
final List<RouteBase> inboxRoutes = [
  GoRoute(
    path: AppRoutes.notifications,
    name: 'notifications',
    builder: (context, state) => const NotificationPage(),
  ),
  GoRoute(
    path: AppRoutes.notificationDetail,
    name: 'notification-detail',
    builder: (context, state) => NotificationDetailPage(notificationId: state.pathParameters['id'] ?? ''),
  ),
];
