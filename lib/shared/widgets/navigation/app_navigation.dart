import 'package:material_ui/material_ui.dart';

import 'package:emas/core/utils/navigation_extension.dart';
import 'package:emas/shared/theme/app_colors.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;
  final double elevation;
  final bool centerTitle;

  const AppAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.bottom,
    this.backgroundColor,
    this.elevation = 0,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: titleWidget ?? (title != null ? Text(title!) : null),
      actions: actions,
      leading: leading,
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: backgroundColor,
      elevation: elevation,
      bottom: bottom,
      centerTitle: centerTitle,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}

/// Tombol back standar aplikasi (Figma: caret kiri biru `color-blue-600`).
///
/// Dipakai [AppPageBar] dan app bar custom agar semua panah back seragam.
/// Default aksinya `popOrGo`: kembali bila bisa, selain itu ke dashboard.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  /// Ganti hanya bila latar tidak kontras dengan biru (mis. di atas foto).
  final Color color;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.color = AppColors.secondary500,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: Icon(Icons.chevron_left_rounded, size: 28, color: color),
      onPressed: onPressed ?? context.popOrGo,
    );
  }
}
