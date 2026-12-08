import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/core/bloc/notification_bloc.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_cubit.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_unread_cubit.dart';
import 'package:emas/features/inbox/presentation/widgets/inbox_style.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Halaman Notifikasi: jadwal lelang, hasil lelang (menang / tidak), dan
/// pengembalian deposit. Dikelompokkan: Hari ini, Kemarin, Sebelumnya.
class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InboxCubit>(
      create: (_) {
        final cubit = getIt<InboxCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: BlocListener<NotificationBloc, NotificationState>(
        // Push baru saat halaman terbuka → muat ulang daftar dari server.
        listenWhen: (prev, curr) => curr.receivedCount != prev.receivedCount,
        listener: (context, _) => unawaited(context.read<InboxCubit>().load()),
        child: BlocConsumer<InboxCubit, InboxState>(
        // Samakan badge lonceng dengan jumlah belum dibaca di halaman ini.
        listener: (context, state) {
          if (state is InboxLoaded) context.read<InboxUnreadCubit>().setCount(state.unreadCount);
        },
        builder: (context, state) {
          final unread = state is InboxLoaded ? state.unreadCount : 0;
          return AppScaffoldWrapper(
            backgroundColor: AppColors.white,
            appBar: AppPageBar(
              title: 'Notifikasi',
              actions: [
                if (unread > 0)
                  TextButton(
                    onPressed: () => unawaited(context.read<InboxCubit>().markAllRead()),
                    child: const AppText(
                      'Tandai dibaca',
                      variant: AppTextVariant.bodySmall,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary500,
                    ),
                  ),
              ],
            ),
            body: switch (state) {
              InboxLoading() => const _InboxSkeleton(),
              InboxFailure(:final message) => ErrorStateWidget(
                  message: message,
                  onRetry: () => unawaited(context.read<InboxCubit>().load()),
                ),
              InboxLoaded(:final items) => RefreshIndicator(
                  onRefresh: () => context.read<InboxCubit>().load(),
                  child: items.isEmpty ? const _InboxEmpty() : _InboxList(state: state),
                ),
            },
          );
        },
        ),
      ),
    );
  }
}

/// Daftar dikelompokkan per hari; halaman berikutnya dimuat saat scroll
/// mendekati bawah (skeleton di bawah; gagal → Coba lagi).
class _InboxList extends StatelessWidget {
  final InboxLoaded state;

  const _InboxList({required this.state});

  static const double _loadMoreThreshold = 400;

  static String _groupOf(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff <= 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return 'Sebelumnya';
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    String? group;
    for (final item in state.items) {
      final g = _groupOf(item.createdAt);
      if (g != group) {
        group = g;
        rows.add(_GroupHeader(title: g));
      }
      rows.add(_NotificationTile(item: item));
    }
    if (state.loadMoreFailed) {
      rows.add(
        Padding(
          padding: const EdgeInsets.all(AppSpacings.md),
          child: Column(
            children: [
              const AppText('Gagal memuat notifikasi berikutnya', color: AppColors.textSecondary),
              TextButton(
                onPressed: () => unawaited(context.read<InboxCubit>().loadMore()),
                child: const AppText('Coba lagi', color: AppColors.info500),
              ),
            ],
          ),
        ),
      );
    } else if (state.hasMore) {
      rows.add(const _InboxSkeletonTile());
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < _loadMoreThreshold && state.hasMore && !state.loadMoreFailed) {
          unawaited(context.read<InboxCubit>().loadMore());
        }
        return false;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacings.lg),
        children: rows,
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;

  const _GroupHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.md, AppSpacings.md, AppSpacings.xs),
      child: AppText(title, variant: AppTextVariant.labelMedium, fontWeight: FontWeight.w700, color: AppColors.neutral500),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final InboxNotification item;

  const _NotificationTile({required this.item});

  /// Tandai dibaca (badge langsung berkurang) lalu buka halaman detail.
  Future<void> _onTap(BuildContext context) async {
    unawaited(context.read<InboxCubit>().markRead(item.id));
    await context.push(AppRoutes.notificationDetailPath(item.id));
  }

  @override
  Widget build(BuildContext context) {
    final style = inboxStyleOf(item.type);
    return Material(
      // Belum dibaca → latar kuning muda.
      color: item.isRead ? AppColors.white : AppColors.primary50.withValues(alpha: 0.5),
      child: InkWell(
        onTap: () => unawaited(_onTap(context)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: style.background, shape: BoxShape.circle),
                child: Icon(style.icon, size: 22, color: style.color),
              ),
              const AppSpacer.sm(horizontal: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppText(
                            item.title,
                            fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w700,
                            color: AppColors.textDark,
                            maxLines: 2,
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: AppSpacings.xs, top: 6),
                            decoration: const BoxDecoration(color: AppColors.error500, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const AppSpacer.xxs(),
                    AppText(
                      item.message,
                      variant: AppTextVariant.bodySmall,
                      color: AppColors.neutral600,
                      maxLines: 3,
                    ),
                    const AppSpacer.xs(),
                    AppText(inboxTimeLabel(item.createdAt), variant: AppTextVariant.labelSmall, color: AppColors.neutral400),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxEmpty extends StatelessWidget {
  const _InboxEmpty();

  @override
  Widget build(BuildContext context) {
    // ListView agar tetap bisa ditarik untuk refresh.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 120),
        EmptyStateWidget(
          icon: Icons.notifications_none_rounded,
          title: 'Belum ada notifikasi',
          subtitle: 'Info jadwal lelang, hasil lelang, dan pengembalian deposit akan muncul di sini.',
        ),
      ],
    );
  }
}

/// Skeleton halaman: header grup + baris notifikasi, mengikuti posisi teks
/// [_GroupHeader] dan [_NotificationTile] (lebar baris bervariasi).
class _InboxSkeleton extends StatelessWidget {
  const _InboxSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacings.lg),
      children: [
        const _GroupHeaderSkeleton(),
        for (var i = 0; i < 3; i++) _InboxSkeletonTile(variant: i),
        const _GroupHeaderSkeleton(),
        for (var i = 3; i < 6; i++) _InboxSkeletonTile(variant: i),
      ],
    );
  }
}

class _GroupHeaderSkeleton extends StatelessWidget {
  const _GroupHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.md, AppSpacings.md, AppSpacings.xs),
      child: SizedBox(width: 72, child: SkeletonLines(widthFactors: [1], fontSize: 12)),
    );
  }
}

/// Satu baris skeleton seukuran [_NotificationTile]: ikon bulat 40, judul,
/// pesan 2 baris, waktu.
class _InboxSkeletonTile extends StatelessWidget {
  /// Mengubah lebar baris agar tidak seragam.
  final int variant;

  const _InboxSkeletonTile({this.variant = 0});

  static const _titleWidths = [0.55, 0.75, 0.45, 0.65, 0.5, 0.7];
  static const _lastLineWidths = [0.6, 0.4, 0.8, 0.5, 0.7, 0.35];

  @override
  Widget build(BuildContext context) {
    final v = variant % _titleWidths.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 40, height: 40, borderRadius: 20),
          const AppSpacer.sm(horizontal: true),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLines(widthFactors: [_titleWidths[v]]),
                const AppSpacer.xxs(),
                SkeletonLines(widthFactors: [1, _lastLineWidths[v]], fontSize: 12),
                const AppSpacer.xs(),
                const SkeletonLines(widthFactors: [0.25], fontSize: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
