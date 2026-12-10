import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/presentation/bloc/npl_list/npl_list_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

final _productIcons = {'MM4': Images.carIcon, 'MM2': Images.motorcycleIcon};
final _dateTime = DateFormat('d MMM yyyy, HH.mm', 'id_ID');
final _date = DateFormat('d MMM yyyy', 'id_ID');
final _time = DateFormat('HH.mm', 'id_ID');

enum _NplTab { bills, active }

/// Tab NPL di dashboard: "Beli NPL di sini", lalu dua tab:
/// - **Tagihan** — pesanan NPL `pending` (`GET /npl/orders?status=pending`);
///   tombol Bayar → Cara Pembayaran tagihan itu.
/// - **NPL Aktif** — nomor NPL lunas yang jadwalnya belum lewat
///   (`GET /npl/numbers?status=active`).
///
/// Keduanya 10 per halaman + infinite scroll + pull-to-refresh; berpindah tab
/// memuat ulang tab tujuan.
class BuyNPLLayout extends StatelessWidget {
  const BuyNPLLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NplBillsCubit>(create: (_) => getIt<NplBillsCubit>()..load()),
        BlocProvider<ActiveNplsCubit>(create: (_) => getIt<ActiveNplsCubit>()..load()),
      ],
      child: const _BuyNplView(),
    );
  }
}

class _BuyNplView extends StatefulWidget {
  const _BuyNplView();

  @override
  State<_BuyNplView> createState() => _BuyNplViewState();
}

class _BuyNplViewState extends State<_BuyNplView> {
  _NplTab _tab = _NplTab.bills;

  void _select(_NplTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    unawaited(switch (tab) {
      _NplTab.bills => context.read<NplBillsCubit>().load(),
      _NplTab.active => context.read<ActiveNplsCubit>().load(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.neutral50,
      appBar: AppPageBar(
        title: 'NPL',
        elevation: AppElevations.xs,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppColors.info500),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          const _BuyNPLRow(),
          _NPLTabBar(selected: _tab, onChanged: _select),
          Expanded(
            child: switch (_tab) {
              _NplTab.bills => _NplListView<NplBillsCubit, NplOrder>(
                  emptyText: 'Belum ada tagihan',
                  itemBuilder: (order) => _BillCard(order: order),
                ),
              _NplTab.active => _NplListView<ActiveNplsCubit, PurchasedNpl>(
                  emptyText: 'Belum ada NPL aktif',
                  itemBuilder: (npl) => _ActiveNplCard(npl: npl),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _NPLTabBar extends StatelessWidget {
  final _NplTab selected;
  final ValueChanged<_NplTab> onChanged;

  const _NPLTabBar({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.neutral200)),
      ),
      child: Row(
        children: [
          _TabItem(
            label: 'Tagihan',
            isSelected: selected == _NplTab.bills,
            onTap: () => onChanged(_NplTab.bills),
          ),
          const SizedBox(width: AppSpacings.lg),
          _TabItem(
            label: 'NPL Aktif',
            isSelected: selected == _NplTab.active,
            onTap: () => onChanged(_NplTab.active),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.textPrimary : AppColors.textPrimary;

    return InkWell(
      onTap: onTap,
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacings.md),
              child: AppText(
                label,
                textAlign: TextAlign.center,
                color: color,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 4,
              color: isSelected ? AppColors.blue100 : AppColors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Daftar berhalaman ────────────────────────────────────────────────────────

class _NplListView<C extends NplListCubit<T>, T> extends StatelessWidget {
  final String emptyText;
  final Widget Function(T item) itemBuilder;

  const _NplListView({required this.emptyText, required this.itemBuilder});

  static const double _loadMoreThreshold = 400;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<C, NplListState<T>>(
      builder: (context, state) {
        final cubit = context.read<C>();
        switch (state.status) {
          case NplListStatus.loading:
            return const _ListSkeleton();
          case NplListStatus.failure:
            return ErrorStateWidget(
              message: state.errorMessage ?? 'Gagal memuat data',
              onRetry: () => unawaited(cubit.load()),
            );
          case NplListStatus.loaded:
            break;
        }

        final rows = <Widget>[
          for (final item in state.items) ...[itemBuilder(item), const SizedBox(height: AppSpacings.md)],
        ];
        if (state.loadMoreFailed) {
          rows.add(
            Column(
              children: [
                const AppText('Gagal memuat data berikutnya', color: AppColors.textSecondary),
                TextButton(
                  onPressed: () => unawaited(cubit.loadMore()),
                  child: const AppText('Coba lagi', color: AppColors.info500),
                ),
              ],
            ),
          );
        } else if (state.hasMore) {
          rows.add(const SkeletonBox(width: double.infinity, height: 160, borderRadius: AppRadius.lg));
        }

        return RefreshIndicator(
          onRefresh: cubit.load,
          child: state.items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height * 0.25),
                    _EmptyState(text: emptyText),
                  ],
                )
              : NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification.metrics.extentAfter < _loadMoreThreshold &&
                        state.hasMore &&
                        !state.loadMoreFailed) {
                      unawaited(cubit.loadMore());
                    }
                    return false;
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacings.md),
                    children: rows,
                  ),
                ),
        );
      },
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacings.md),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacings.md),
      itemBuilder: (_, _) => const SkeletonBox(width: double.infinity, height: 160, borderRadius: AppRadius.lg),
    );
  }
}

// ─── Kartu ────────────────────────────────────────────────────────────────────

class _CardShell extends StatelessWidget {
  final Widget child;

  const _CardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      padding: const EdgeInsets.all(AppSpacings.md),
      borderColor: AppColors.neutral300,
      child: child,
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;

  const _Field(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(label, variant: AppTextVariant.labelSmall, color: AppColors.textPrimary),
        const SizedBox(height: 2),
        AppText(value, fontWeight: FontWeight.w700),
      ],
    );
  }
}

/// Satu pesanan `pending`: baris per jenis/cabang/jadwal, batas bayar, total,
/// hitung mundur & tombol Bayar.
class _BillCard extends StatelessWidget {
  final NplOrder order;

  const _BillCard({required this.order});

  Future<void> _pay(BuildContext context) async {
    final bills = context.read<NplBillsCubit>();
    final active = context.read<ActiveNplsCubit>();
    await context.push(
      Uri(path: AppRoutes.paymentGuide, queryParameters: {'payment_id': order.paymentId}).toString(),
    );
    // Kembali dari Cara Pembayaran → status bisa sudah berubah.
    unawaited(bills.load());
    unawaited(active.load());
  }

  @override
  Widget build(BuildContext context) {
    final dueDate = order.expiredAt;
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: AppColors.warning500, size: 20),
              const SizedBox(width: AppSpacings.xs),
              Expanded(
                child: AppText(
                  'Pembelian ${order.totalQuantity} NPL',
                  fontWeight: FontWeight.w600,
                  variant: AppTextVariant.labelMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacings.sm),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacings.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppImage(src: _productIcons[item.productId], width: 24),
                  const SizedBox(width: AppSpacings.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText('${item.productName} · ${item.quantity} NPL', fontWeight: FontWeight.w700),
                        AppText(
                          '${item.branchName} · ${_dateTime.format(item.scheduleStartAt)} WIB',
                          variant: AppTextVariant.labelSmall,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacings.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Field('Bayar sebelum', dueDate != null ? '${_dateTime.format(dueDate)} WIB' : '-')),
              Expanded(child: _Field('Total Tagihan', CurrencyFormatter.rupiah(order.totalAmount))),
            ],
          ),
          const SizedBox(height: AppSpacings.md),
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
          const SizedBox(height: AppSpacings.md),
          Row(
            children: [
              Expanded(
                child: dueDate != null
                    ? _CountdownLabel(dueDate: dueDate, paymentMethodName: order.paymentMethodName)
                    : const AppText(
                        'Selesaikan pembayaran segera',
                        variant: AppTextVariant.labelSmall,
                        color: AppColors.textPrimary,
                      ),
              ),
              const SizedBox(width: AppSpacings.sm),
              SizedBox(
                width: 72,
                height: 32,
                child: AppButton(
                  label: 'Bayar',
                  size: AppButtonSize.small,
                  backgroundColor: AppColors.primary500,
                  foregroundColor: AppColors.textPrimary,
                  borderRadius: AppRadius.full,
                  onPressed: () => unawaited(_pay(context)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Satu nomor NPL aktif.
class _ActiveNplCard extends StatelessWidget {
  final PurchasedNpl npl;

  const _ActiveNplCard({required this.npl});

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppImage(src: _productIcons[npl.productId], width: 24),
              const SizedBox(width: AppSpacings.xs),
              Expanded(
                child: AppText(
                  'NPL ${npl.productName}',
                  fontWeight: FontWeight.w600,
                  variant: AppTextVariant.labelMedium,
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.full),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: npl.nplNumber));
                  AppToast.show('Nomor NPL disalin', type: AppToastType.success);
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.copy_rounded, size: 18, color: AppColors.neutral500),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacings.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Field('Nomor NPL', npl.nplNumber)),
              Expanded(
                child: _Field(
                  'Jadwal',
                  '${_date.format(npl.scheduleStartAt)}, ${_time.format(npl.scheduleStartAt)} WIB',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacings.sm),
          _Field('Lokasi', npl.branchName),
        ],
      ),
    );
  }
}

class _CountdownLabel extends StatefulWidget {
  final DateTime dueDate;
  final String paymentMethodName;

  const _CountdownLabel({
    required this.dueDate,
    required this.paymentMethodName,
  });

  @override
  State<_CountdownLabel> createState() => _CountdownLabelState();
}

class _CountdownLabelState extends State<_CountdownLabel> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _computeRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _computeRemaining());
    });
  }

  Duration _computeRemaining() {
    final diff = widget.dueDate.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  String get _formatted {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(_remaining.inHours)}:${two(_remaining.inMinutes.remainder(60))}:${two(_remaining.inSeconds.remainder(60))}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const baseStyle = TextStyle(
      fontFamily: 'Inter',
      fontSize: 12,
      color: AppColors.textPrimary,
    );

    return RichText(
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
      text: TextSpan(
        style: baseStyle,
        children: [
          const TextSpan(text: 'Bayar dalam '),
          TextSpan(
            text: _formatted,
            style: const TextStyle(
              color: AppColors.info500,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' dengan ${widget.paymentMethodName}'),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String text;

  const _EmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.neutral300),
        const SizedBox(height: AppSpacings.md),
        AppText(text, color: AppColors.textPrimary, textAlign: TextAlign.center),
      ],
    );
  }
}

class _BuyNPLRow extends StatelessWidget {
  const _BuyNPLRow();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () async {
        await context.push(AppRoutes.buyNpl);
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(
          top: AppSpacings.lg,
          left: AppSpacings.md,
          right: AppSpacings.md,
          bottom: AppSpacings.xs,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacings.md,
          vertical: AppSpacings.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary500,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              'Beli NPL di sini',
              fontWeight: FontWeight.w600,
            ),
            Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
