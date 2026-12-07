import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/core/bloc/notification_bloc.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_unread_cubit.dart';
import 'package:emas/shared/widgets/notification/notification_widgets.dart';

/// Ikon lonceng dengan badge jumlah notifikasi belum dibaca (`unread_count`
/// dari server). Tap → halaman Notifikasi.
///
/// Jumlah diperbarui saat widget tampil, saat kembali dari halaman
/// Notifikasi, saat aplikasi kembali dari background, dan saat push baru
/// diterima (pakai `unread_count` dari push bila ada, tanpa request).
class InboxBell extends StatefulWidget {
  final Widget child;

  const InboxBell({super.key, required this.child});

  @override
  State<InboxBell> createState() => _InboxBellState();
}

class _InboxBellState extends State<InboxBell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<InboxUnreadCubit>().refresh());
    // Push yang masuk saat aplikasi di background tidak lewat NotificationBloc.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(context.read<InboxUnreadCubit>().refresh()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final cubit = context.read<InboxUnreadCubit>();
    await context.push(AppRoutes.notifications);
    unawaited(cubit.refresh());
  }

  void _onPush(BuildContext context, NotificationState state) {
    final cubit = context.read<InboxUnreadCubit>();
    final count = state.lastReceived?.unreadCount;
    if (count != null) {
      cubit.setCount(count);
    } else {
      unawaited(cubit.refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationBloc, NotificationState>(
      listenWhen: (prev, curr) => curr.receivedCount != prev.receivedCount,
      listener: _onPush,
      child: BlocBuilder<InboxUnreadCubit, int>(
        builder: (context, count) => NotificationBadge(
          count: count,
          onTap: () => unawaited(_open()),
          child: widget.child,
        ),
      ),
    );
  }
}
