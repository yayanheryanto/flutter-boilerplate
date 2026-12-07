import 'package:material_ui/material_ui.dart';

// ─── NotificationBadge ────────────────────────────────────────────────────────

/// Badge jumlah notifikasi belum dibaca di atas [child].
///
/// [count] dari server (`unread_count`, lihat `InboxUnreadCubit`); 0 → tanpa
/// badge.
class NotificationBadge extends StatelessWidget {
  final Widget child;
  final int count;
  final VoidCallback? onTap;
  final Color? badgeColor;
  final Color? textColor;

  const NotificationBadge({
    super.key,
    required this.child,
    required this.count,
    this.onTap,
    this.badgeColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (count > 0)
            Positioned(
              top: -4,
              right: -4,
              child: _BadgeCount(
                count: count,
                badgeColor: badgeColor ?? Theme.of(context).colorScheme.error,
                textColor: textColor ?? Theme.of(context).colorScheme.onError,
              ),
            ),
        ],
      ),
    );
  }
}

class _BadgeCount extends StatelessWidget {
  final int count;
  final Color badgeColor;
  final Color textColor;

  const _BadgeCount({
    required this.count,
    required this.badgeColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: badgeColor.withValues(alpha: 0.4), blurRadius: 4, spreadRadius: 1),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
