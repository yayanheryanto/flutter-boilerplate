import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_cubit.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_unread_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/bottomsheets/app_bottom_sheet.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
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
                  child: items.isEmpty ? const _InboxEmpty() : _InboxList(items: items),
                ),
            },
          );
        },
      ),
    );
  }
}

class _InboxList extends StatelessWidget {
  final List<InboxNotification> items;

  const _InboxList({required this.items});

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
    for (final item in items) {
      final g = _groupOf(item.createdAt);
      if (g != group) {
        group = g;
        rows.add(_GroupHeader(title: g));
      }
      rows.add(_NotificationTile(item: item));
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacings.lg),
      children: rows,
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

/// Ikon & warna per jenis notifikasi.
({IconData icon, Color color, Color background}) _styleOf(InboxNotificationType type) => switch (type) {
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
String _timeLabel(DateTime date) {
  final now = DateTime.now();
  final time = DateFormat('HH.mm', 'id_ID').format(date);
  final dayDiff = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (dayDiff <= 0) return time;
  if (dayDiff == 1) return 'Kemarin, $time';
  return '${DateFormat('d MMM yyyy', 'id_ID').format(date)}, $time';
}

class _NotificationTile extends StatelessWidget {
  final InboxNotification item;

  const _NotificationTile({required this.item});

  Future<void> _onTap(BuildContext context) async {
    final cubit = context.read<InboxCubit>();
    unawaited(cubit.markRead(item.id));
    await _NotificationDetailSheet.show(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final style = _styleOf(item.type);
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
                            variant: AppTextVariant.bodyMedium,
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
                    AppText(_timeLabel(item.createdAt), variant: AppTextVariant.labelSmall, color: AppColors.neutral400),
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

/// Detail notifikasi + aksi lanjutan sesuai jenis.
class _NotificationDetailSheet {
  static Future<void> show(BuildContext context, InboxNotification item) {
    final style = _styleOf(item.type);
    final (String label, String route)? action = switch (item.type) {
      InboxNotificationType.auctionSchedule => ('Lihat Lelang', AppRoutes.auctionList),
      InboxNotificationType.auctionWon => ('Lakukan Pelunasan', AppRoutes.payment),
      _ => null,
    };

    return AppCustomBottomSheet.show<void>(
      context,
      content: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacings.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: style.background, shape: BoxShape.circle),
              child: Icon(style.icon, size: 26, color: style.color),
            ),
            const AppSpacer.md(),
            AppText(item.title, variant: AppTextVariant.titleMedium, fontWeight: FontWeight.w700),
            const AppSpacer.xs(),
            AppText(_timeLabel(item.createdAt), variant: AppTextVariant.labelSmall, color: AppColors.neutral400),
            const AppSpacer.md(),
            AppText(item.message, color: AppColors.neutral700, height: 1.5),
            if (action != null) ...[
              const AppSpacer.lg(),
              AppButton(
                label: action.$1,
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(context.push(action.$2));
                },
              ),
            ],
          ],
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

class _InboxSkeleton extends StatelessWidget {
  const _InboxSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.only(top: AppSpacings.md),
      itemBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacings.md, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 40, height: 40, borderRadius: 20),
            AppSpacer.sm(horizontal: true),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 180, height: 14),
                  AppSpacer.xs(),
                  SkeletonBox(width: double.infinity, height: 12),
                  AppSpacer.xxs(),
                  SkeletonBox(width: 220, height: 12),
                  AppSpacer.xs(),
                  SkeletonBox(width: 60, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
