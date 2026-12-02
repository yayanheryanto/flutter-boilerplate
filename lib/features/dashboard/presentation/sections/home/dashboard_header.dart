import 'dart:async';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/shared/widgets/notification/notification_widgets.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + AppSpacings.md,
        left: AppSpacings.md,
        right: AppSpacings.md,
        bottom: AppSpacings.md,
      ),
      child: Row(
        children: [
          AppImage(
            src: Images.emasTextIcon,
          ),
          const Spacer(),
          NotificationBadge(
            onTap: () => unawaited(context.push(AppRoutes.notifications)),
            child: AppImage(src: Images.notificationIcon),
          ),
        ],
      ),
      // ── Notification bell ─────────────────────────────────────────
    );
  }
}
