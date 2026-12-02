import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/shared/theme/app_colors.dart';

/// Ikon & warna per jenis notifikasi.
({IconData icon, Color color, Color background}) inboxStyleOf(InboxNotificationType type) => switch (type) {
      InboxNotificationType.auctionSchedule => (
          icon: Icons.event_available_rounded,
          color: AppColors.secondary500,
          background: AppColors.info50,
        ),
      InboxNotificationType.auctionWon => (
          icon: Icons.emoji_events_rounded,
          color: AppColors.warning600,
          background: AppColors.primary50,
        ),
      InboxNotificationType.auctionLost => (
          icon: Icons.gavel_rounded,
          color: AppColors.neutral500,
          background: AppColors.neutral100,
        ),
      InboxNotificationType.depositRefund => (
          icon: Icons.account_balance_wallet_rounded,
          color: AppColors.success500,
          background: AppColors.success50,
        ),
      InboxNotificationType.other => (
          icon: Icons.notifications_rounded,
          color: AppColors.neutral500,
          background: AppColors.neutral100,
        ),
    };

/// "10.30" (hari ini), "Kemarin, 10.30", atau "28 Nov 2026, 10.30".
String inboxTimeLabel(DateTime date) {
  final now = DateTime.now();
  final time = DateFormat('HH.mm', 'id_ID').format(date);
  final dayDiff = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (dayDiff <= 0) return time;
  if (dayDiff == 1) return 'Kemarin, $time';
  return '${DateFormat('d MMM yyyy', 'id_ID').format(date)}, $time';
}
