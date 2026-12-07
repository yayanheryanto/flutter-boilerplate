import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_detail_cubit.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_unread_cubit.dart';
import 'package:emas/features/inbox/presentation/widgets/inbox_style.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Detail notifikasi (`/notifications/:id`): ikon, judul, waktu, pesan
/// lengkap, info tambahan sesuai jenis, dan tombol aksi.
///
/// Mengambil data berdasarkan id, jadi bisa dibuka langsung dari push
/// notification / deep link.
class NotificationDetailPage extends StatelessWidget {
  final String notificationId;

  const NotificationDetailPage({super.key, required this.notificationId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InboxDetailCubit>(
      create: (context) {
        final cubit = getIt<InboxDetailCubit>();
        final unread = context.read<InboxUnreadCubit>();
        // Detail menandai dibaca di server → perbarui badge lonceng (juga saat
        // dibuka dari push notification, bukan dari halaman Notifikasi).
        unawaited(cubit.load(notificationId).then((_) => unread.refresh()));
        return cubit;
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: const AppPageBar(title: 'Detail Notifikasi'),
        body: BlocBuilder<InboxDetailCubit, InboxDetailState>(
          builder: (context, state) => switch (state) {
            InboxDetailLoading() => const _DetailSkeleton(),
            InboxDetailFailure(:final message) => ErrorStateWidget(
                message: message,
                onRetry: () => unawaited(context.read<InboxDetailCubit>().load(notificationId)),
              ),
            InboxDetailLoaded(:final item) => _DetailContent(item: item),
          },
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  final InboxNotification item;

  const _DetailContent({required this.item});

  /// Aksi lanjutan per jenis notifikasi.
  (String label, String route)? get _action => switch (item.type) {
        InboxNotificationType.auctionSchedule => ('Lihat Lelang', AppRoutes.auctionList),
        InboxNotificationType.auctionWon => ('Lakukan Pelunasan', AppRoutes.payment),
        _ => null,
      };

  static String _formatDateTime(String? iso) {
    final date = DateTime.tryParse(iso ?? '');
    return date == null ? '' : '${DateFormat('d MMM yyyy, HH.mm', 'id_ID').format(date)} WIB';
  }

  static String _formatAmount(String? value) {
    final amount = int.tryParse(value ?? '');
    return amount == null ? '' : CurrencyFormatter.rupiah(amount);
  }

  /// Baris info dari `data` (hanya yang terisi).
  List<(String, String)> get _infoRows {
    final d = item.data;
    final bank = [d['bank_name'], d['bank_account']].whereType<String>().join(' ');
    final rows = <(String, String)>[
      ('Lelang', d['auction_name'] ?? ''),
      ('Waktu Mulai', _formatDateTime(d['starts_at'])),
      (
        item.type == InboxNotificationType.depositRefund ? 'Nominal Deposit' : 'Harga Akhir',
        _formatAmount(d['amount']),
      ),
      ('Batas Pelunasan', _formatDateTime(d['payment_due_at'])),
      ('Rekening Tujuan', bank),
    ];
    return rows.where((r) => r.$2.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final style = inboxStyleOf(item.type);
    final action = _action;
    final rows = _infoRows;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: style.background, shape: BoxShape.circle),
                  child: Icon(style.icon, size: 30, color: style.color),
                ),
                const AppSpacer.md(),
                AppText(item.title, variant: AppTextVariant.titleMedium, fontWeight: FontWeight.w700),
                const AppSpacer.xs(),
                AppText(inboxTimeLabel(item.createdAt), variant: AppTextVariant.labelSmall, color: AppColors.neutral400),
                const AppSpacer.md(),
                const Divider(height: 1, color: AppColors.neutral200),
                const AppSpacer.md(),
                AppText(item.message, color: AppColors.neutral700, height: 1.5),
                if (rows.isNotEmpty) ...[
                  const AppSpacer.lg(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacings.md),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.neutral200),
                    ),
                    child: Column(
                      children: [
                        for (final (i, (label, value)) in rows.indexed) ...[
                          if (i > 0) const AppSpacer.sm(),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: AppText(label, variant: AppTextVariant.bodySmall, color: AppColors.neutral500),
                              ),
                              const AppSpacer.sm(horizontal: true),
                              Expanded(
                                flex: 3,
                                child: AppText(
                                  value,
                                  variant: AppTextVariant.bodySmall,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (action != null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, AppSpacings.md),
              child: AppButton(
                label: action.$1,
                onPressed: () => unawaited(context.push(action.$2)),
              ),
            ),
          ),
      ],
    );
  }
}

/// Skeleton dengan susunan sama seperti isi detail.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(AppSpacings.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 56, height: 56, borderRadius: 28),
          AppSpacer.md(),
          SkeletonBox(width: 240, height: 20),
          AppSpacer.xs(),
          SkeletonBox(width: 90, height: 12),
          AppSpacer.md(),
          Divider(height: 1, color: AppColors.neutral200),
          AppSpacer.md(),
          SkeletonBox(width: double.infinity, height: 14),
          AppSpacer.xs(),
          SkeletonBox(width: double.infinity, height: 14),
          AppSpacer.xs(),
          SkeletonBox(width: 200, height: 14),
          AppSpacer.lg(),
          SkeletonBox(width: double.infinity, height: 96, borderRadius: 12),
        ],
      ),
    );
  }
}
