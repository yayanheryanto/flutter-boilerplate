import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/core/bloc/notification_bloc.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_unread_cubit.dart';
import 'package:emas/shared/widgets/notification/notification_widgets.dart';

/// Ikon lonceng dengan badge jumlah notifikasi belum dibaca (`unread_count`
/// dari `GET /notifications`). Tap → halaman Notifikasi.
///
/// Jumlah dimuat ulang saat widget tampil, saat kembali dari halaman
/// Notifikasi, dan saat push notification baru diterima.
class InboxBell extends StatefulWidget {
  final Widget child;

  const InboxBell({super.key, required this.child});

  @override
  State<InboxBell> createState() => _InboxBellState();
}

class _InboxBellState extends State<InboxBell> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<InboxUnreadCubit>().refresh());
  }

  Future<void> _open() async {
    final cubit = context.read<InboxUnreadCubit>();
    await context.push(AppRoutes.notifications);
    unawaited(cubit.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationBloc, NotificationState>(
      // Push notification baru → kemungkinan ada notifikasi inbox baru.
      listenWhen: (prev, curr) => curr.notifications.length > prev.notifications.length,
      listener: (context, _) => unawaited(context.read<InboxUnreadCubit>().refresh()),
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
