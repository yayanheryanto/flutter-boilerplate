import 'dart:async';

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
final _due = DateFormat('d MMM yyyy, HH:mm', 'id_ID');
final _date = DateFormat('d MMM yyyy', 'id_ID');
final _time = DateFormat('HH.mm', 'id_ID');

/// Sub-tab di tab NPL. Query `npl_tab` di `/dashboard` ([fromQuery]).
enum NplTab {
  bills,
  active;

  static NplTab fromQuery(String? value) => value == 'active' ? NplTab.active : NplTab.bills;
}

/// Tab NPL — **sedang disembunyikan** dari bottom navigation dashboard.
/// "Beli NPL di sini", lalu dua tab:
/// - **Tagihan** — pesanan NPL `pending` (`GET /npl/orders?status=pending`);
///   tombol Bayar → Cara Pembayaran tagihan itu.
/// - **NPL Aktif** — nomor NPL lunas yang jadwalnya belum lewat
///   (`GET /npls?status=active`).
///
/// Keduanya 10 per halaman + infinite scroll + pull-to-refresh; berpindah tab
/// memuat ulang tab tujuan.
class BuyNPLLayout extends StatelessWidget {
  final NplTab initialTab;

  /// "Pakai NPL" di NPL Aktif (lelang sudah dimulai) → biasanya pindah ke tab
  /// Ikut Lelang; disediakan dashboard.
  final VoidCallback? onUseNpl;

  const BuyNPLLayout({super.key, this.initialTab = NplTab.bills, this.onUseNpl});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NplBillsCubit>(
          create: (_) {
            final cubit = getIt<NplBillsCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<ActiveNplsCubit>(
          create: (_) {
            final cubit = getIt<ActiveNplsCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
      ],
      child: _BuyNplView(initialTab: initialTab, onUseNpl: onUseNpl),
    );
  }
}

class _BuyNplView extends StatefulWidget {
  final NplTab initialTab;
  final VoidCallback? onUseNpl;

  const _BuyNplView({required this.initialTab, this.onUseNpl});

  @override
  State<_BuyNplView> createState() => _BuyNplViewState();
}

class _BuyNplViewState extends State<_BuyNplView> {
  late NplTab _tab = widget.initialTab;

  void _select(NplTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    unawaited(switch (tab) {
      NplTab.bills => context.read<NplBillsCubit>().load(),
      NplTab.active => context.read<ActiveNplsCubit>().load(),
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
              NplTab.bills => _NplListView<NplBillsCubit, NplOrder>(
                  emptyText: 'Belum ada tagihan',
                  itemBuilder: (order) => _BillCard(order: order),
                ),
              NplTab.active => _NplListView<ActiveNplsCubit, PurchasedNpl>(
                  emptyText: 'Belum ada NPL aktif',
                  itemBuilder: (npl) => _ActiveNplCard(npl: npl, onUse: widget.onUseNpl),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _NPLTabBar extends StatelessWidget {
  final NplTab selected;
  final ValueChanged<NplTab> onChanged;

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
            isSelected: selected == NplTab.bills,
            onTap: () => onChanged(NplTab.bills),
          ),
          const SizedBox(width: AppSpacings.lg),
          _TabItem(
            label: 'NPL Aktif',
            isSelected: selected == NplTab.active,
            onTap: () => onChanged(NplTab.active),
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

/// Satu pesanan `pending`: blok per jenis lelang, batas bayar & total,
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
          for (final (index, item) in order.items.indexed) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacings.sm),
                child: Divider(height: 1, thickness: 1, color: AppColors.neutral300),
              ),
            _BillItem(item: item),
          ],
          const SizedBox(height: AppSpacings.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacings.sm, vertical: AppSpacings.xs),
            decoration: BoxDecoration(
              color: AppColors.blue100.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _Field('Bayar sebelum', dueDate != null ? '${_due.format(dueDate)} WIB' : '-')),
                Expanded(child: _Field('Total Tagihan', CurrencyFormatter.rupiah(order.totalAmount))),
              ],
            ),
          ),
          const SizedBox(height: AppSpacings.sm),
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

/// Satu baris pesanan: jenis lelang, jumlah NPL, lokasi & jadwal.
class _BillItem extends StatelessWidget {
  final NplOrderItem item;

  const _BillItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AuctionHeader(productId: item.productId, productName: item.productName),
        const SizedBox(height: AppSpacings.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Field('Jumlah NPL', '${item.quantity}')),
            Expanded(child: _Field('Lokasi', item.branchName)),
          ],
        ),
        const SizedBox(height: AppSpacings.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Field('Tanggal Lelang', _date.format(item.scheduleStartAt))),
            Expanded(child: _Field('Waktu Lelang', '${_time.format(item.scheduleStartAt)} WIB')),
          ],
        ),
      ],
    );
  }
}

/// Satu nomor NPL aktif: jenis lelang, nomor, lokasi & jadwal, hitung mundur
/// ke jadwal lelang. "Pakai NPL" aktif saat lelang sudah dimulai.
class _ActiveNplCard extends StatelessWidget {
  final PurchasedNpl npl;
  final VoidCallback? onUse;

  const _ActiveNplCard({required this.npl, this.onUse});

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AuctionHeader(productId: npl.productId, productName: npl.productName),
          const SizedBox(height: AppSpacings.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Field('Nomor NPL', npl.nplNumber)),
              Expanded(child: _Field('Lokasi', npl.branchName)),
            ],
          ),
          const SizedBox(height: AppSpacings.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Field('Tanggal Lelang', _date.format(npl.scheduleStartAt))),
              Expanded(child: _Field('Waktu Lelang', '${_time.format(npl.scheduleStartAt)} WIB')),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacings.sm),
            child: Divider(height: 1, thickness: 1, color: AppColors.neutral300),
          ),
          _Ticker(
            builder: (now) {
              final remaining = npl.scheduleStartAt.difference(now);
              final started = remaining <= Duration.zero;
              return Row(
                children: [
                  Expanded(
                    child: started
                        ? const AppText(
                            'Lelang sedang berlangsung',
                            variant: AppTextVariant.labelSmall,
                            color: AppColors.textPrimary,
                          )
                        : RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppColors.textPrimary),
                              children: [
                                const TextSpan(text: 'Lelang dalam '),
                                TextSpan(
                                  text: _formatRemaining(remaining),
                                  style: const TextStyle(color: AppColors.info500, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(width: AppSpacings.sm),
                  SizedBox(
                    width: 96,
                    height: 32,
                    child: AppButton(
                      label: 'Pakai NPL',
                      size: AppButtonSize.small,
                      backgroundColor: AppColors.primary500,
                      foregroundColor: AppColors.textPrimary,
                      borderRadius: AppRadius.full,
                      onPressed: started ? onUse : null,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Ikon + "Live Auction {jenis}".
class _AuctionHeader extends StatelessWidget {
  final String productId;
  final String productName;

  const _AuctionHeader({required this.productId, required this.productName});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppImage(src: _productIcons[productId], width: 24),
        const SizedBox(width: AppSpacings.sm),
        Expanded(
          child: AppText(
            'Live Auction $productName',
            fontWeight: FontWeight.w600,
            variant: AppTextVariant.labelMedium,
          ),
        ),
      ],
    );
  }
}

/// `hh:mm:ss`; lebih dari sehari → `N hari hh:mm:ss`.
String _formatRemaining(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final clock = '${two(d.inHours.remainder(24))}:${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}';
  return d.inDays > 0 ? '${d.inDays} hari $clock' : clock;
}

/// Membangun ulang [builder] setiap detik dengan waktu sekarang.
class _Ticker extends StatefulWidget {
  final Widget Function(DateTime now) builder;

  const _Ticker({required this.builder});

  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(DateTime.now());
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
